export A3_DIR="$HOME/csec759-advsoft/Assignment3_Tool"
cd "$HOME/SQLiFuzz-final"

for n in 10; do
  pages=""
  for i in $(seq 1 "$n"); do
    if [ -n "$pages" ]; then pages+=",";
    fi
    pages+="scale_ep${i}.php"
  done

  for seed in 1 2 3; do
    MAX_CONCURRENT_FUZZ=1 "$A3_DIR/scripts/run_trial.sh" \
      "$pages" "scaling_${n}" baseline "$seed" 0 1

    MAX_CONCURRENT_FUZZ=1 "$A3_DIR/scripts/run_trial.sh" \
      "$pages" "scaling_${n}" prototype "$seed" 1 1
  done
done
