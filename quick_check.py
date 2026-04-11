import xml.etree.ElementTree as ET
import sys

xml_file = sys.argv[1] if len(sys.argv) > 1 else 'output.xml'

try:
    tree = ET.parse(xml_file)
    root = tree.getroot()
    
    # Get suite and test info
    suite = root.find('.//suite')
    print(f"Suite: {suite.get('name') if suite else 'Unknown'}")
    
    # Get all tests
    tests = root.findall('.//test')
    passed = sum(1 for t in tests if t.find('status').get('status') == 'PASS')
    failed = sum(1 for t in tests if t.find('status').get('status') == 'FAIL')
    skipped = sum(1 for t in tests if t.find('status').get('status') == 'SKIP')
    
    print(f"Total: {len(tests)}, Pass: {passed}, Fail: {failed}, Skip: {skipped}")
    
    # Show failed tests
    if failed > 0:
        print(f"\nFailed Tests:")
        for t in tests:
            status = t.find('status')
            if status.get('status') == 'FAIL':
                print(f"  - {t.get('name')}")
                if status.text:
                    print(f"    Error: {status.text[:100]}")
except Exception as e:
    print(f"Error: {e}")
    sys.exit(1)

