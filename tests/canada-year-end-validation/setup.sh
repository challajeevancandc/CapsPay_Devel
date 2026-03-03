#!/bin/bash
# Setup script for Canada Year-End Validation tests
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Canada Year-End Validation — Setup ==="

# 1. Check brew
command -v brew >/dev/null 2>&1 || { echo "ERROR: Homebrew not found. Install from https://brew.sh"; exit 1; }

# 2. Install unixodbc (required by pyodbc)
echo "Installing unixodbc..."
brew install unixodbc 2>/dev/null || echo "unixodbc already installed"

# 3. Install Microsoft ODBC Driver 17
if brew list msodbcsql17 >/dev/null 2>&1; then
    echo "ODBC Driver 17 already installed"
else
    echo "Installing Microsoft ODBC Driver 17..."
    brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
    HOMEBREW_ACCEPT_EULA=Y brew install msodbcsql17
fi

# 4. Create virtual environment (always fresh to ensure correct linking)
if [ -d ".venv" ]; then
    echo "Removing old virtual environment..."
    rm -rf .venv
fi
echo "Creating virtual environment..."
python3 -m venv .venv

# 5. Install Python dependencies
echo "Installing Python dependencies..."
source .venv/bin/activate
pip install --upgrade pip -q
pip install -r requirements.txt -q
pip install --force-reinstall --no-cache-dir pyodbc -q

# 6. Check .env
if [ -f ".env" ]; then
    if grep -q "^TEST_DB_SERVER=$" .env; then
        echo ""
        echo "=== ACTION REQUIRED ==="
        echo "Edit .env and fill in your database credentials:"
        echo "  $SCRIPT_DIR/.env"
        echo ""
    fi
else
    echo ""
    echo "=== ACTION REQUIRED ==="
    echo "Create .env with your database credentials."
    echo ""
fi

# 7. Verify driver is accessible
echo "Verifying ODBC driver..."
source .venv/bin/activate
python3 -c "import pyodbc; print('Available drivers:', pyodbc.drivers())"

echo ""
echo "=== Setup complete ==="
echo ""
echo "To run tests:"
echo "  cd $SCRIPT_DIR"
echo "  source .venv/bin/activate"
echo "  pytest -v --tb=short"
