/*****************************************************************************/
/*** HEADER INCLUDES *********************************************************/

#include <benchmark/benchmark.h>

#include <boost/range/algorithm.hpp>
#include <boost/range/numeric.hpp>

#include <cstddef>
#include <cstdint>
#include <random>
#include <vector>

/*****************************************************************************/
/*** FREE FUNCTIONS **********************************************************/

static std::size_t count(const std::vector<int>& numbers, int threshold)
{
    auto overflow = [](auto value) {
        return [value](auto item) {
            return item > value;
        };
    };

    return static_cast<std::size_t>(boost::count_if(numbers, overflow(threshold)));
}

/*****************************************************************************/
/*** BENCHMARKS **************************************************************/

static void BM_counter(benchmark::State& state)
{
    constexpr std::mt19937::result_type seed = 1;

    constexpr int threshold = 100;
    constexpr std::size_t num_of_items = 1'000;

    std::mt19937 rng{seed};
    std::uniform_int_distribution<std::int32_t> dist{0, num_of_items};

    std::vector<int> numbers(static_cast<std::size_t>(num_of_items));
    boost::range::generate(numbers, [&] { return dist(rng); });

    benchmark::DoNotOptimize(numbers.data());

    for (auto _ : state)
    {
        auto result = count(numbers, threshold);
        benchmark::DoNotOptimize(result);
    }
}

BENCHMARK(BM_counter);
