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
        


def run_batch_audit(input_folder: str, output_metrics_file: str):
    """
    Orchestrates the auditing of multiple contracts from a CSV.
    Input CSV format: filename,root_contract
    """

    if not os.path.exists(input_folder):
        print(f"[-] Error: Folder {input_folder} not found.")
        return

    # Filter files by extension and sort them for consistency
    files = [f for f in os.listdir(input_folder) if f.endswith("sol")]
    files.sort()

    print(f"[*] Found {len(files)} files in {input_folder}. Starting audit...")

    for filename in files:
            key = f"{filename}"
            print(f"[*] Processing: {key} ...")
            raw_logs="nooone"
            try:
                # 1. Setup Commands
                # cmd1 is the auditor (target of metrics)
                cmd1 = ["solc-verify.py", os.path.join(input_folder, filename), "--verbose", "--show-warnings"]
                # cmd2 is the JSON processor (not measured)
                cmd2 = ["python3", "solcverify_parser.py", "-i", "-"]

                # 2. Launch Proc1 (The Auditor)
                proc1 = subprocess.Popen(
                    cmd1,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.PIPE,
                    text=True
                )

                # 3. Launch Proc2 (The Parser)
                proc2 = subprocess.Popen(
                    cmd2,
                    stdin=proc1.stdout,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.PIPE,
                    text=True
                )
                proc1_peek_output = []
                

                # 4. Async Drain for Proc2's final JSON
                final_json_chunks = []
                
                drain_thread = threading.Thread(target=drain, args=(proc2.stdout, final_json_chunks))
                
                drain_thread.start()

                # 5. MONITOR PROC1 ONLY
                ps1 = psutil.Process(proc1.pid)
                max_mem_proc1 = 0
                start_clock = time.perf_counter()

                while proc1.poll() is None:
                    try:
                        # Current RSS of the main auditor process
                        current_mem = ps1.memory_info().rss
                        # Recursively add memory of compilers (solc) or solvers (z3)
                        for child in ps1.children(recursive=True):
                            current_mem += child.memory_info().rss

                        if current_mem > max_mem_proc1:
                            max_mem_proc1 = current_mem

                        time.sleep(0.1)
                    except (psutil.NoSuchProcess, psutil.AccessDenied):
                        break

                # Measurement point: Proc1 has finished
                stop_clock = time.perf_counter()

                # Allow the parser a moment to finish processing the final stream
                try:
                    proc2.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    print("tle")
                    pass
                drain_thread.join()

                duration = round(stop_clock - start_clock, 3)
                peak_mb = round(max_mem_proc1 / (1024 * 1024), 2)

                stdout_final = "".join(final_json_chunks)
                stderr_proc1 = proc1.stderr.read()

                # 6. Extract JSON result from the second script
                idx = stdout_final.find('{')
                if idx == -1:
                    # If JSON fails, check if the auditor itself crashed
                    error_hint = stderr_proc1[:150] if stderr_proc1 else "No output from parser."
                    raise ValueError(f"No JSON generated. Auditor stderr: {error_hint}")

                # Find the first '{' to ignore any debug logs before the JSON payload

                audit_json = json.loads(stdout_final[idx:])

                type_breakdown = []
                #print("yuppa", raw_logs[-400:], audit_json, cmd1)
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
                    "mem_mb": peak_mb,
                    "total": audit_json.get("total"),
                    "summary": audit_json.get("verifier_summary"),
                    "type_breakdown": audit_json.get("type_breakdown")
                }
                
                # --- Metrics Assembly ---

                # 3. INCREMENTAL DISK WRITES
                save_incremental_json(output_metrics_file, key, metrics)
                
                print(f"[+] Success: {key} saved to disk. ({duration:.2f}s) Mem: {peak_mb} MB")

            except (json.JSONDecodeError, ValueError) as e:
                # --- AUTO-DEBUG BLOCK ---
                print(f"[-] JSON Error for {key}: {str(e)}")
                if error_hint:
                    print(f"    [Subprocess Stderr]: {stderr_proc1}...") # Print first 500 chars of error
                
                error_msg = {
                    "error": "JSON_PARSE_FAILURE",
                    "details": str(e),
                    "stdout_preview": stdout_final[:500] if stdout_final else "EMPTY",
                    "stderr_full": stderr_proc1 if stderr_proc1 else "No error output."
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
    print(f"    -> Metrics summary: {output_metrics_file}")

if __name__ == "__main__":
    # Configure your paths here
    run_batch_audit(
        input_folder="/tp/cont",
        output_metrics_file="tp/audit_metrics_sv_na.json"
    )
