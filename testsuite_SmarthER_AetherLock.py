import csv
import json
import time
import subprocess
import os
import threading
import psutil
import re
from typing import Dict, Any

def get_last_contract_name(file_path: str) -> str:
    """
    Parses a Solidity file to find the last defined 'contract ContractName' or 'library/interface'.
    """
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Regex to find all contract-like definitions
        matches = re.findall(r"(?:contract|library|interface|abstract\s+contract)\s+([a-zA-Z_]\w*)", content)
        if matches:
            return matches[-1]  # Return the last one defined in the file
    except Exception as e:
        print(f"[-] Error parsing {file_path}: {e}")
    return None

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

def run_batch_audit(csv_path: str, output_metrics_file: str):
    """
    Orchestrates the auditing of multiple contracts from a CSV.
    Input CSV format: filename,root_contract
    """
    if not os.path.isdir(csv_path):
        print(f"[-] Error: Directory {csv_path} not found.")
        return

    # Filter for .sol files
    sol_files = [f for f in os.listdir(csv_path) if f.endswith(".sol")]
    print(f"[*] Found {len(sol_files)} contracts in {csv_path}")
    # sometimes the script cannot auto run these below contracts. uncomment below line and rerun.
    #ppv={"41aa9df60c41b07bf4f4cc1b8b3e6c9e25669a9e_Digipolis.sol":"Digipolis", "412aCAd86FFa3b287C1043ab4e56F7C4A6A9e385_GACStaking.sol":"GACStaking", "4153c843d4563656752c8a4FE811678ab3927324_UNICORN.sol":"UNICORN", "419af7843ac46e5ba8a300fcb897b42bf6a95cb9_Moonrunners2D.sol":"Moonrunners2D", "41506b83a4ed8c16e16c824bfd75c63e36eb5605_DOFI.sol":"DOFI", "41E0e7fA11261bdEddbEa6F9596d0F7e84f6165b_TokenTimelock.sol":"TokenTimelock", "410adce627311feee1e285f85e8ca4bd290c9062_ValhallaPepe.sol":"ValhallaPepe", "4105e7c729206a447a8b3a564ebbbd71945ea67d_SaleVesting.sol":"SaleVesting", "4145829a7f0fa5f52380b495549be3c0adea7a36_HAINU.sol":"HAINU", "4130d8a28c73bd5dbf8f4f08bc05fb780442baf2_NFT.sol":"NFT"}
    for filename in sol_files:
            if filename not in ppv.keys(): continue
            file_path = os.path.join(csv_path, filename)
            #root_contract=get_last_contract_name(file_path) #get_last_contract_name(file_path)  root_contract = ppv[filename]
            root_contract = ppv[filename]
            key = f"{filename}:{ppv[filename]}"
            #key = f"{filename}:{root_contract}"
            print(f"[*] Processing: {key} ...")
            
            # Start timing the execution
            
            try:
                cmd = [
                    "python3", "main.py",
                    "--path", file_path, "--targets", "all", "--goal", "all",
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
    print(f"    -> Metrics summary: {output_metrics_file}")

if __name__ == "__main__":
    # Configure your paths here
    run_batch_audit(
        csv_path="tp/noannot/sol",
        output_metrics_file="tp/audit_metrics_na_al_2.json"
    )
