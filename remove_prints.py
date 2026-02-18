import os
import re

def remove_print_statements(file_path):
    """Remove print statements from a Dart file"""
    try:
        with open(file_path, 'r', encoding='utf-8') as file:
            content = file.read()
        
        original_content = content
        
        # Pattern to match print statements (including multiline)
        patterns = [
            r'print\s*\([^;]*\);\s*\n?',  # Simple print statements
            r'print\s*\(\s*[\'"][^\'\"]*[\'"]\s*\);\s*\n?',  # String literals
            r'print\s*\(\s*[\'"][^\'\"]*[\'"]\s*\+[^;]*\);\s*\n?',  # String concatenation
            r'print\s*\(\s*[\'"]\$[^;]*\);\s*\n?',  # String interpolation
            r'print\s*\(\s*[^;]*\$\{[^}]*\}[^;]*\);\s*\n?',  # Complex interpolation
            r'print\s*\([^)]*\);\s*\n?',  # General print statements
        ]
        
        # Remove print statements
        for pattern in patterns:
            content = re.sub(pattern, '', content, flags=re.MULTILINE | re.DOTALL)
        
        # Clean up extra empty lines
        content = re.sub(r'\n\s*\n\s*\n', '\n\n', content)
        
        # Only write if content changed
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as file:
                file.write(content)
            return True
        return False
        
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
        return False

def process_directory(directory):
    """Process all Dart files in directory recursively"""
    files_modified = 0
    total_files = 0
    
    for root, dirs, files in os.walk(directory):
        # Skip build and cache directories
        dirs[:] = [d for d in dirs if d not in ['.dart_tool', 'build', '.git', 'node_modules']]
        
        for file in files:
            if file.endswith('.dart'):
                file_path = os.path.join(root, file)
                total_files += 1
                
                if remove_print_statements(file_path):
                    files_modified += 1
                    print(f"Modified: {file_path}")
    
    return files_modified, total_files

if __name__ == "__main__":
    project_root = r"c:\Users\Kavya\StudioProjects\vertical_living"
    
    print("Starting to remove print statements...")
    print(f"Processing directory: {project_root}")
    
    modified, total = process_directory(project_root)
    
    print(f"\nCompleted!")
    print(f"Total Dart files processed: {total}")
    print(f"Files modified: {modified}")
    print(f"Print statements removed from {modified} files")