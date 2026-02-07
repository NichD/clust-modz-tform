# Wine Quality Clustering Analysis

Educational demonstration of hierarchical clustering on the Wine Quality dataset, exploring how preprocessing choices (Standard Z-Score vs. Modified Z-Score) impact cluster structure when working with skewed data.

## What This Demonstrates

- **Modified Z-Score** preserves data structure in skewed distributions with outliers
- **Standard Z-Score** compresses data when outliers inflate mean/std
- **Hierarchical clustering** reveals wine groupings independent of quality labels
- **Dual annotations** show quality scores and wine type (red vs. white) overlays

**Dataset:** 6,497 Portuguese wines with 11 physicochemical features ([UCI ML Repository](https://archive.ics.uci.edu/ml/datasets/wine+quality))

## Setup

### Option 1: Local Virtual Environment

```bash
# Clone and navigate to repo
git clone https://github.com/NichD/clust-modz-tform.git
cd clust-modz-tform

# Create virtual environment
python -m venv .venv

# Activate virtual environment
source .venv/bin/activate          # macOS/Linux
# OR
.venv\Scripts\activate              # Windows

# Install dependencies
pip install -r requirements.txt

# Launch Jupyter
jupyter notebook demo.ipynb
```

### Option 2: Docker Container (System Agnostic)

**Build and run (~800 MB image):**
```bash
# Build image (auto-detects architecture: Intel/AMD/Apple Silicon)
docker build -t wine-clustering:slim .

# Run container
docker run -p 8888:8888 -v $(pwd):/workspace wine-clustering:slim

# Access Jupyter at http://localhost:8888
# (Token printed in terminal)
```

**Common scenarios:**
```bash
# Custom port (if 8888 is occupied)
docker run -p 9999:8888 -v $(pwd):/workspace wine-clustering:slim

# Development mode (no token - insecure, local only)
docker run -p 8888:8888 -v $(pwd):/workspace wine-clustering:slim \
  jupyter notebook --ip=0.0.0.0 --no-browser --allow-root \
  --NotebookApp.token=''
```

**Architecture-specific builds (if auto-detect fails):**
```bash
# Intel/AMD
docker build --platform linux/amd64 -t wine-clustering:slim .

# Apple Silicon (M1/M2/M3)
docker build --platform linux/arm64 -t wine-clustering:slim .
```

## Requirements

- Python 3.10+
- Dependencies: `numpy`, `pandas`, `scipy`, `matplotlib`, `seaborn`, `jupyter`

Full list in `requirements.txt`.

## Key Outputs

- 5 presentation-ready plots comparing preprocessing methods
- Hierarchical clustermap with quality + wine type annotations
- Separate legend figures for slide integration

## Citation

P. Cortez, A. Cerdeira, F. Almeida, T. Matos and J. Reis.  
*Modeling wine preferences by data mining from physicochemical properties.*  
Decision Support Systems, Elsevier, 47(4):547-553, 2009.

## License

MIT License (notebook) | UCI ML Repository Terms (dataset)
