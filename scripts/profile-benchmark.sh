#!/bin/sh
set -eu

#------------------------------------------------------------------------------
# SHELL FUNCTIONS
#------------------------------------------------------------------------------

help() {
    cat << EOF | sed 's/^    //'
    Usage: $0 <benchmark> [OPTION]...

    Options:
     --type=<type>       Profiler mode stat or record
                         [<type>=stat|record]
                         (default: stat)
      --repeat=<count>   Repetition count of the profiler
                         (default: 1)
      --iterate=<count>  Iteration count of the benchmark
                         (default: 1)
      --pin=<core>       Pin profiler and benchmark to CPU
                         (default: unpinned)
      --out=<path>       Output path of the perf report
                         (default:terminal)
EOF
}

#------------------------------------------------------------------------------
# MAIN SCRIPT
#------------------------------------------------------------------------------

benchmark=""
type="stat"

out=""

repetition=1
iteration=1

core=""

while [ $# -gt 0 ]; do
    case $1 in
        --type=*)
            type=${1#*=}
        ;;
        --repeat*)
            repetition=${1#*=}
        ;;
        --iterate*)
            iteration=${1#*=}
        ;;
        --pin=*)
            core=${1#*=}
        ;;
        --out=*)
            out=${1#*=}
        ;;
        -h|--help)
            help
            exit 0
        ;;
        -*)
            echo "Invalid option: $1" >&2
            exit 1
        ;;
        *)
            if [ -n "$benchmark" ]; then
                echo "Unexpected argument: $1" >&2
                exit 1
            fi
            benchmark=$1
        ;;
    esac
    shift
done

if [ -z "$benchmark" ]; then
    help >&2
    exit 1
fi

case $type in
    stat)
        set -- perf stat -r "$repetition" \
            -e '{cycles,instructions,branches,branch-misses}:u' \
            -e '{L1-dcache-loads,L1-dcache-load-misses}:u'
    ;;
    record)
        set -- perf record \
            -e cycles:u,branch-misses:u,L1-dcache-load-misses:u
    ;;
    *)
        echo "Invalid type: $type" >&2
        exit 1
    ;;
esac

if [ -n "$out" ]; then
    set -- "$@" -o "$out"
fi

if [ -n "$core" ]; then
    set -- taskset -c "$core" "$@"
fi

"$@" "$benchmark" --benchmark_min_time="${iteration}x"
