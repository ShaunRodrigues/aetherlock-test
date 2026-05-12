import csv
import json
import time
import subprocess
import os
import threading
import psutil
from typing import Dict, Any

def drain(pipe, chunks):
    """Drain a pipe into a list of chunks in a background thread."""
    for line in iter(pipe.readline, ''):
        chunks.append(line)
    pipe.close()

def save_incremental_json(filepath: str, key: str, data: Any):
    """Utility to update a JSON dictionary on disk key-by-key."""
    current_data = {}
    if os.path.exists(filepath):
        try:
            with open(filepath, 'r', encoding='utf-8') as f:
                current_data = json.load(f)
        except json.JSONDecodeError:
            # Handle cases where file might be corrupted or empty
            current_data = {}
            
    current_data[key] = data
    
    with open(filepath, 'w', encoding='utf-8') as f:
        json.dump(current_data, f, indent=4)

def run_batch_audit(csv_path: str, output_results_file: str, output_metrics_file: str):
    """
    Orchestrates the auditing of multiple contracts from a CSV.
    Input CSV format: filename,root_contract
    """
    full_bundle_results = {}
    metrics_log = {}

    if not os.path.exists(csv_path):
        print(f"[-] Error: CSV file {csv_path} not found.")
        return

    stdout, stderr = "", ""

    with open(csv_path, mode='r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            filename = row['filename']
            root_contract = row['root_contract']
            key = f"{filename}:{root_contract}"
            
            print(f"[*] Processing: {key} ...")
            
            # Start timing the execution
            
            try:
                cmd = [
                    "python3", "main.py",
                    "--path", filename, "--targets", "all", "--goal", "all",
                    "-r", root_contract
                ]

                proc = subprocess.Popen(
                    cmd,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.PIPE,
                    text=True
                )
                ps_proc = psutil.Process(proc.pid)

                # Drain stdout in background so the pipe never blocks the subprocess
                stdout_chunks = []
                drain_thread = threading.Thread(target=drain, args=(proc.stdout, stdout_chunks))
                drain_thread.start()

                max_mem = 0
                start_clock = time.perf_counter()

                while proc.poll() is None:
                    try:
                        mem_info = ps_proc.memory_info().rss
                        for child in ps_proc.children(recursive=True):
                            mem_info += child.memory_info().rss
                        if mem_info > max_mem:
                            max_mem = mem_info
                        time.sleep(0.1)
                    except (psutil.NoSuchProcess, psutil.AccessDenied):
                        break

                # One final memory sample — process may have peaked just before exiting
                try:
                    max_mem = max(max_mem, ps_proc.memory_info().rss)
                except (psutil.NoSuchProcess, psutil.AccessDenied):
                    pass

                drain_thread.join()
                stop_clock = time.perf_counter()

                stdout = ''.join(stdout_chunks)
                stderr = proc.stderr.read()

                duration = stop_clock - start_clock
                peak_memory_mb = round(max_mem / (1024 * 1024), 2)

                # Find the first '{' to ignore any debug logs before the JSON payload
                idx = stdout.find('{')
                if idx == -1:
                    raise ValueError("No JSON found in stdout")

                audit_json = json.loads(stdout[idx:])

                type_breakdown = []
                for severity, findings in audit_json.get("findings_by_severity", {}).items():
                    for finding in findings:
                        type_breakdown.append({
                            "vulnerability": finding.get("vulnerability"),
                            "severity": severity,
                            "signature": finding.get("signature"),
                            "line": finding.get("line_no")
                        })
                
                # Assembly
                metrics = {
                    "time": round(duration, 3),
                    "mem_mb": peak_memory_mb,
                    "total": audit_json.get("summary", {}).get("total_vulnerabilities", 0),
                    "type_breakdown": type_breakdown
                }
                
                # --- Metrics Assembly ---

                # 3. INCREMENTAL DISK WRITES
                save_incremental_json(output_results_file, key, audit_json)
                save_incremental_json(output_metrics_file, key, metrics)
                
                print(f"[+] Success: {key} saved to disk. ({duration:.2f}s) Mem: {peak_memory_mb} MB")

            except (json.JSONDecodeError, ValueError) as e:
                # --- AUTO-DEBUG BLOCK ---
                print(f"[-] JSON Error for {key}: {str(e)}")
                if stderr:
                    print(f"    [Subprocess Stderr]: {stderr[:500]}...") # Print first 500 chars of error
                
                error_msg = {
                    "error": "JSON_PARSE_FAILURE",
                    "details": str(e),
                    "stdout_preview": stdout[:500] if stdout else "EMPTY",
                    "stderr_full": stderr if stderr else "No error output."
                }
                save_incremental_json(output_metrics_file, key, error_msg)

            except Exception as e:
                print(f"[-] Unexpected Script Error for {key}: {str(e)}")
                save_incremental_json(output_metrics_file, key, {"error": "SCRIPT_CRASH", "details": str(e)})

    # --- FINAL WRITES ---
    
    # Save the deep results (Complete Audit Data)
    #with open(output_results_file, "w", encoding='utf-8') as f:
    #    json.dump(full_bundle_results, f, indent=4)
    #    
    ## Save the flat metrics (Time and Vulnerability Matrix)
    #with open(output_metrics_file, "w", encoding='utf-8') as f:
    #    json.dump(metrics_log, f, indent=4)

    print(f"\n[!] Audit Cycle Complete.")
    print(f"    -> Full results: {output_results_file}")
    print(f"    -> Metrics summary: {output_metrics_file}")

if __name__ == "__main__":
    # Configure your paths here
    run_batch_audit(
        csv_path="tp/contracts.csv",
        output_results_file="tp/audit_full_results2.json",
        output_metrics_file="tp/audit_metrics2.json"
    )
