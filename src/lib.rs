use pyo3::prelude::*;
use sysinfo::System;

/// Formats a greeting message with system information
#[pyfunction]
fn greet(name: &str) -> PyResult<String> {
    let mut sys = System::new_all();
    sys.refresh_all();

    let os_name = System::name().unwrap_or_else(|| "Unknown".to_string());
    let os_version = System::os_version().unwrap_or_else(|| "Unknown".to_string());
    let hostname = System::host_name().unwrap_or_else(|| "Unknown".to_string());

    let greeting = format!(
        "Hello, {}! 🦀\n\
        Running on: {} {} ({})",
        name, os_name, os_version, hostname
    );

    Ok(greeting)
}

#[pymodule]
fn _core(m: &Bound<'_, PyModule>) -> PyResult<()> {
    m.add_function(wrap_pyfunction!(greet, m)?)?;
    Ok(())
}
