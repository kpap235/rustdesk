fn main() {
    #[cfg(windows)]
    {
        use std::io::Write;
        let mut res = winres::WindowsResource::new();
        res.set_icon("../../res/icon.ico")
            .set_language(winapi::um::winnt::MAKELANGID(
                winapi::um::winnt::LANG_ENGLISH,
                winapi::um::winnt::SUBLANG_ENGLISH_US,
            ))
            .set_manifest_file("../../res/manifest.xml");
        // Exelixisnet: show our product name and release number in the file's
        // properties (Windows otherwise shows "RustDesk" and the RustDesk version).
        println!("cargo:rerun-if-env-changed=EXELIXIS_VERSION");
        println!("cargo:rerun-if-env-changed=EXELIXIS_DISPLAY_NAME");
        let name = std::env::var("EXELIXIS_DISPLAY_NAME")
            .ok()
            .filter(|s| !s.trim().is_empty())
            .unwrap_or_else(|| "Exelixisnet IT Support".to_owned());
        res.set("ProductName", &name)
            .set("FileDescription", &format!("{} (based on RustDesk)", name))
            .set("CompanyName", &name);
        if let Ok(v) = std::env::var("EXELIXIS_VERSION") {
            let parts: Vec<u64> = v.trim().split('.').filter_map(|x| x.parse().ok()).collect();
            if parts.len() == 3 {
                let packed = (parts[0] << 48) | (parts[1] << 32) | (parts[2] << 16);
                res.set("FileVersion", v.trim())
                    .set("ProductVersion", v.trim())
                    .set_version_info(winres::VersionInfo::FILEVERSION, packed)
                    .set_version_info(winres::VersionInfo::PRODUCTVERSION, packed);
            }
        }
        match res.compile() {
            Err(e) => {
                write!(std::io::stderr(), "{}", e).unwrap();
                std::process::exit(1);
            }
            Ok(_) => {}
        }
    }
}
