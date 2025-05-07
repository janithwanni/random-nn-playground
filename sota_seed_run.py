import pandas as pd
from execute import execute 
import gc
import joblib
import time
import secrets
from joblib import Parallel, delayed
import numpy as np
import json
import argparse
import hashlib
import os

def _execute(args):
    print(args)
    train_df  = pd.read_parquet(args[2])
    test_df = pd.read_parquet(args[3])
    # data_df = pd.read_parquet(args[4])
    # e = execute(neuron=args[0], seed=args[1], train=train_df, test=test_df, data=data_df)
    e = execute(neuron=args[0], seed=args[1], train=train_df, test=test_df)
    return e

# TODO: Untested llm code
def classify_points(x, y, line_mat):
    # Sort the line by x-values
    line_sort = line_mat[np.argsort(line_mat[:, 0])]

    # Extract x and y columns
    xs = line_sort[:, 0]
    ys = line_sort[:, 1]

    # For each tx in x, find the segment index where tx <= xs[i]
    inds = np.searchsorted(xs, x, side='right')

    # Initialize output
    inp_y = np.empty_like(x)

    # Case 1: 0 < ind < len(xs)
    mid_mask = (inds > 0) & (inds < len(xs))
    i = inds[mid_mask]
    x0 = xs[i - 1]
    x1 = xs[i]
    y0 = ys[i - 1]
    y1 = ys[i]
    tx = x[mid_mask]

    inp_y[mid_mask] = y0 + (y1 - y0) * ((tx - x0) / (x1 - x0))

    # Case 2: ind == 0 → before first segment
    inp_y[inds == 0] = ys[0]

    # Case 3: ind >= len(xs) → beyond last segment
    inp_y[inds >= len(xs)] = np.max(ys)

    # Final classification
    return np.where(inp_y > y, "A", "B")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("jsonstr")
    parser.add_argument("neurons")
    parser.add_argument("perval")
    args = parser.parse_args()
    neurons = args.neurons.split(",")
    per_val = int(args.perval)
    print(f"Received arguments {args.jsonstr}")

    jsonstr_hash = hashlib.sha1(bytes(args.jsonstr, 'ascii')).hexdigest()
    train_fname = f"data/train_df_{jsonstr_hash}.parquet.lz4"
    test_fname = f"data/test_df_{jsonstr_hash}.parquet.lz4"
    nrows = 10000 
    out_ts = time.time()

    if not os.path.exists(train_fname) or not os.path.exists(test_fname):
        rng = np.random.default_rng(12345)
        x = rng.uniform(-10, 10, nrows)
        y = rng.uniform(-10, 10, nrows)
        # with open("nodes.json") as f:
        #     line_mat = np.array(json.load(f))
        line_mat = np.array(json.loads(args.jsonstr))
        classes = classify_points(x,y,line_mat)
        data = pd.DataFrame({"x":x, "y":y, "class":classes})

        indices = rng.permutation(len(data))
        # Split index
        split_idx = int(data.shape[0] * 0.5)
        # Get training and testing indices
        train_idx, test_idx = indices[:split_idx], indices[split_idx:]
        # Subset the DataFrame
        train_df = data.iloc[train_idx].reset_index(drop=True)
        test_df = data.iloc[test_idx].reset_index(drop=True)

        # data_fname = f"data/pop_df_f{out_ts}.parquet.lz4" 
        train_df.to_parquet(train_fname, compression="lz4", index=False)
        test_df.to_parquet(test_fname, compression="lz4", index=False)
    # data.to_parquet(data_fname, compression="lz4", index=False)
    # args = [5, 21750]
    # per_val = 7
    # Define possible values for each argument
    neuron_values = []
    for n in neurons:
        neuron_values += ([int(n)] * per_val)
    # neuron_values = ([4] * per_val) + ([5] * per_val)
    # neuron_values = ([5] * 50)
    seeds_to_try = [secrets.randbelow(99999) for i in range(len(neuron_values))]
    # Generate all possible combinations
    combinations = list(zip(
        neuron_values, seeds_to_try,
        [train_fname] * nrows,
        [test_fname] * nrows #,
        # [data_fname] * len(range(x.shape[0]))
    ))

    start = time.time()
    res = Parallel(n_jobs=8)(delayed(_execute)(c) for c in combinations)
    pd.DataFrame(res).to_parquet(f"metrics/result_{out_ts}.parquet.lz4", compression = "lz4", index=False)
    # res = _execute(args)
    # print(f"Time taken {time.time() - start} to get {res}")
    print(f"Time taken {time.time() - start}")


if __name__ == "__main__":
    main()

