import re
import sys

def replace_colors(content):
    # Mapping of hardcoded colors to theme colors
    replacements = {
        r'Colors\.white': 'Theme.of(context).colorScheme.surface',
        r'Colors\.black': 'Theme.of(context).colorScheme.onSurface',
        r'Colors\.grey\s*\.\s*withAlpha\(\s*20\s*\)': 'Theme.of(context).colorScheme.onSurface.withAlpha(20)',
        r'Colors\.grey': 'Theme.of(context).colorScheme.onSurfaceVariant',
        r'const Color\(0xFFFFFFFF\)': 'Theme.of(context).colorScheme.surface',
        r'const Color\(0xFFF8FAFC\)': 'Theme.of(context).colorScheme.surfaceContainerLowest',
        r'const Color\(0xFFF1F5F9\)': 'Theme.of(context).colorScheme.surfaceContainerLow',
        r'const Color\(0xFFEEF2FF\)': 'Theme.of(context).colorScheme.primaryContainer',
        r'const Color\(0xFFDCFCE7\)': 'Theme.of(context).colorScheme.secondaryContainer',
        r'const Color\(0xFFFEE2E2\)': 'Theme.of(context).colorScheme.errorContainer',
        r'const Color\(0xFFE2E8F0\)': 'Theme.of(context).colorScheme.outlineVariant',
        r'const Color\(0xFFCBD5E1\)': 'Theme.of(context).colorScheme.outline',
        r'const Color\(0xFF94A3B8\)': 'Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(150)',
        r'const Color\(0xFF64748B\)': 'Theme.of(context).colorScheme.onSurfaceVariant',
        r'const Color\(0xFF0F172A\)': 'Theme.of(context).colorScheme.onSurface',
        r'const Color\(0xFF1E293B\)': 'Theme.of(context).colorScheme.onSurface',
        r'const Color\(0xFF4F46E5\)': 'Theme.of(context).colorScheme.primary',
        r'const Color\(0xFF15803D\)': 'Theme.of(context).colorScheme.secondary',
        r'const Color\(0xFFDC2626\)': 'Theme.of(context).colorScheme.error',
        r'const Color\(0xFFB91C1C\)': 'Theme.of(context).colorScheme.error',
        
        # Non-const versions
        r'Color\(0xFFFFFFFF\)': 'Theme.of(context).colorScheme.surface',
        r'Color\(0xFFF8FAFC\)': 'Theme.of(context).colorScheme.surfaceContainerLowest',
        r'Color\(0xFFF1F5F9\)': 'Theme.of(context).colorScheme.surfaceContainerLow',
        r'Color\(0xFFEEF2FF\)': 'Theme.of(context).colorScheme.primaryContainer',
        r'Color\(0xFFDCFCE7\)': 'Theme.of(context).colorScheme.secondaryContainer',
        r'Color\(0xFFFEE2E2\)': 'Theme.of(context).colorScheme.errorContainer',
        r'Color\(0xFFE2E8F0\)': 'Theme.of(context).colorScheme.outlineVariant',
        r'Color\(0xFFCBD5E1\)': 'Theme.of(context).colorScheme.outline',
        r'Color\(0xFF94A3B8\)': 'Theme.of(context).colorScheme.onSurfaceVariant.withAlpha(150)',
        r'Color\(0xFF64748B\)': 'Theme.of(context).colorScheme.onSurfaceVariant',
        r'Color\(0xFF0F172A\)': 'Theme.of(context).colorScheme.onSurface',
        r'Color\(0xFF1E293B\)': 'Theme.of(context).colorScheme.onSurface',
        r'Color\(0xFF4F46E5\)': 'Theme.of(context).colorScheme.primary',
        r'Color\(0xFF15803D\)': 'Theme.of(context).colorScheme.secondary',
        r'Color\(0xFFDC2626\)': 'Theme.of(context).colorScheme.error',
        r'Color\(0xFFB91C1C\)': 'Theme.of(context).colorScheme.error',
        
        r'Colors\.red': 'Theme.of(context).colorScheme.error',
        r'Colors\.green': 'Theme.of(context).colorScheme.secondary',
    }
    
    for pattern, replacement in replacements.items():
        content = re.sub(pattern, replacement, content)
        
    # Hacky const removal for lines containing Theme.of(context)
    lines = content.split('\n')
    for i in range(len(lines)):
        if 'Theme.of(context)' in lines[i]:
            lines[i] = re.sub(r'\bconst\s+', '', lines[i])
            
            # If the line ends with a comma and has open parens but no Theme.of(context), 
            # we might need to remove const on previous lines (e.g. multi-line widget).
            # This is a bit complex, let's just do a backward search for 'const ' on the same statement.
            j = i
            while j >= 0 and j >= i - 5:
                if 'const ' in lines[j] and ('Text(' in lines[j] or 'TextStyle(' in lines[j] or 'Icon(' in lines[j] or 'BorderSide(' in lines[j] or 'BoxDecoration(' in lines[j]):
                    lines[j] = re.sub(r'\bconst\s+', '', lines[j])
                if ';' in lines[j] and j != i: break
                j -= 1
                
    return '\n'.join(lines)

files = [
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/stock/stock_movements_screen.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/parts/widgets/part_table.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/parts/widgets/part_form_dialog.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/parts/widgets/stock_movement_dialog.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/parts/widgets/part_card.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/parts/widgets/add_part_button.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/dashboard/dashboard_screen.dart',
    '/home/yeabisra/Documents/OpenSourceProjects/inventory_management_system/frontend/lib/screens/dashboard/daily_sales_screen.dart'
]

for file_path in files:
    try:
        with open(file_path, 'r') as f:
            content = f.read()
        
        new_content = replace_colors(content)
        
        with open(file_path, 'w') as f:
            f.write(new_content)
        print(f"Updated {file_path}")
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
