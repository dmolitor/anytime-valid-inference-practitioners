tugboat create \
  -e .binder/ \
  -e .claude/ \
  -e .venv/ \
  -e 'data/*' \
  -e '!data/.gitignore' \
  -e 'data-raw/' \
  -e 'figures/*' \
  -e '!figures/.gitignore' \
  -e renv/ \
  -e replication/ \
  -e .Renviron \
  -e .Rprofile \
  -e .env \
  -e pyproject.toml \
  -e uv.lock \
  -e log.txt \
  --no-detect-python

# Ensure that building the Docker image works
tugboat build -n anytime-valid-practitioners

tugboat binderize --no-detect-python -b "main"