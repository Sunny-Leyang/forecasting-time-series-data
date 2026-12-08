#!/usr/bin/env python3
"""Run the analysis in a fresh R kernel and save the outputs under build/."""

import json
import shutil
from pathlib import Path
from tempfile import TemporaryDirectory

import nbformat
from jupyter_client import KernelManager
from jupyter_client.kernelspec import KernelSpecManager
from nbclient import NotebookClient

ROOT = Path(__file__).resolve().parents[1]


def main():
    r = shutil.which("R")
    if r is None:
        raise SystemExit("R was not found. Activate the Conda environment from environment.yml.")

    notebook = nbformat.read(ROOT / "notebooks/Project2.ipynb", as_version=4)
    notebook.cells.append(nbformat.v4.new_code_cell('source("scripts/export_results.R")'))
    kernel = notebook.metadata.kernelspec
    output = ROOT / "build/Project2.executed.ipynb"

    # Give the run its own kernel spec and connection file. No user kernel is needed.
    with TemporaryDirectory(prefix="brent-kernel-") as temporary:
        runtime = Path(temporary)
        kernel_dir = runtime / "kernels" / kernel.name
        kernel_dir.mkdir(parents=True)
        spec = {
            "argv": [r, "--vanilla", "--slave", "-e", "IRkernel::main()",
                     "--args", "{connection_file}"],
            "display_name": kernel.display_name,
            "language": "R",
        }
        (kernel_dir / "kernel.json").write_text(json.dumps(spec), encoding="utf-8")
        manager = KernelManager(
            kernel_name=kernel.name,
            kernel_spec_manager=KernelSpecManager(
                kernel_dirs=[str(kernel_dir.parent)], ensure_native_kernel=False
            ),
            connection_file=str(runtime / "connection.json"),
        )
        client = NotebookClient(
            notebook, km=manager, timeout=240, startup_timeout=60, record_timing=False
        )
        print("Running Project2.ipynb in a fresh R kernel", flush=True)
        client.execute(cwd=str(ROOT), cleanup_kc=True)

    nbformat.write(notebook, output)
    print(f"Completed all notebook cells. See {output.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
