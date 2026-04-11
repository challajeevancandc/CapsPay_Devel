import xml.etree.ElementTree as ET

tree = ET.parse('results/output.xml')
root = tree.getroot()

tests = root.findall('.//test')
failed_tests = [t for t in tests if t.find('status').get('status') == 'FAIL']

for i, test in enumerate(failed_tests[:5], 1):
    name = test.get('name')
    status = test.find('status')
    error = status.text if status.text else "No error message"
    print(f"\n{'='*80}")
    print(f"{i}. {name}")
    print(f"{'='*80}")
    print(error[:1000])

