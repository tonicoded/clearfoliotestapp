#!/usr/bin/env python3
"""
Build Check Script for ClearFolio
This checks for common build issues and provides fixes
"""

import os
import glob

def check_file_exists(path, description):
    """Check if a file exists"""
    if os.path.exists(path):
        print(f"✅ {description}: Found")
        return True
    else:
        print(f"❌ {description}: Missing")
        return False

def check_import_statements():
    """Check for missing imports in Swift files"""
    print("\n🔍 Checking import statements...")
    
    swift_files = glob.glob("clearfolio/**/*.swift", recursive=True)
    issues = []
    
    for file_path in swift_files:
        with open(file_path, 'r') as f:
            content = f.read()
            
        # Check for ObservableObject without Combine import
        if "ObservableObject" in content and "import Combine" not in content:
            issues.append(f"{file_path}: Missing 'import Combine' for ObservableObject")
        
        # Check for @Published without Combine import  
        if "@Published" in content and "import Combine" not in content:
            issues.append(f"{file_path}: Missing 'import Combine' for @Published")
            
        # Check for PhotosPicker without PhotosUI import
        if "PhotosPicker" in content and "import PhotosUI" not in content:
            issues.append(f"{file_path}: Missing 'import PhotosUI' for PhotosPicker")
    
    if issues:
        print("❌ Import issues found:")
        for issue in issues:
            print(f"   - {issue}")
        return False
    else:
        print("✅ All import statements look good")
        return True

def main():
    print("🔍 ClearFolio Build Check")
    print("=" * 40)
    
    # Check essential files
    files_to_check = [
        ("clearfolio.xcodeproj/project.pbxproj", "Xcode project file"),
        ("clearfolio/clearfolio.entitlements", "Entitlements file"),
        ("clearfolio/clearfolioApp.swift", "Main app file"),
        ("clearfolio/ContentView.swift", "ContentView file"),
    ]
    
    file_check_passed = True
    for file_path, description in files_to_check:
        if not check_file_exists(file_path, description):
            file_check_passed = False
    
    # Check imports
    import_check_passed = check_import_statements()
    
    print("\n" + "=" * 40)
    if file_check_passed and import_check_passed:
        print("🎉 Build check passed! The app should compile.")
        print("\nNext steps:")
        print("1. Open clearfolio.xcodeproj in Xcode")
        print("2. Select iPhone simulator")  
        print("3. Build and run (Cmd+R)")
        print("\nIf you get build errors:")
        print("- Make sure iOS deployment target is 18.0+")
        print("- Clean build folder (Cmd+Shift+K)")
        print("- Try building again")
    else:
        print("⚠️ Build check found issues. Fix the above problems first.")
    
    print(f"\n📱 Test with mock mode enabled (no Supabase needed)")
    print(f"🔗 To set up Supabase: Run the SQL in MANUAL_SUPABASE_SETUP.sql")

if __name__ == "__main__":
    main()