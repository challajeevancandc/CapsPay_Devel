#\!/bin/bash
# Setup script for Canada Year-End Validation tests
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Canada Year-End Validation — Setup ==="

# 1. Check brew
if \! command -v brew &>/dev/null; then
    echo "ERROR: Homebrew not found. Install from https://brew.sh"
    exit 1
fi

# 2. Install unixodbc (required by pyodbc)
echo "Installing unixodbc..."
brew install unixodbc 2>/dev/null || echo "unixodbc already installed"

# 3. Install Microsoft ODBC Driver 17
if \! odbcinst -q -d 2>/dev/null | grep -q "ODBC Driver 17"; then
    echo "Installing Microsoft ODBC Driver 17..."
    brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
    HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql17
else
    echo "ODBC Driver 17 already installed"
fi

# 4. Create virtual environment
if [ \! -d ".venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv .venv
else
    echo "Virtual environment already exists"
fi

# 5. Install Python dependencies
echo "Installing Python dependencies..."
source .venv/bin/activate
pip install --upgrade pip -q
pip install -r requirements.txt -q

# 6. Check .env
if [ \! -f ".env" ] || grep -q "^TEST_DB_SERVER=$" .env; then
    echo ""
    echo "=== ACTION REQUIRED ==="
    echo "Edit .env and fill in your database credentials:"
    echo "  $SCRIPT_DIR/.env"
    echo ""
fi

echo "=== Setup complete ==="
echo ""
echo "To run tests:"
echo "  cd $SCRIPT_DIR"
echo "  source .venv/bin/activate"
echo "  pytest -v --tb=short"
