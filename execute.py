import numpy as np 
import pandas as pd
import torch
import gc
from model_utils import run_model, predict, predict_bounds, evaluate, DEVICE
from sklearn.metrics import f1_score, accuracy_score
from itertools import product

def execute(neuron, seed, train, test):
    epoch = 500
    # start model with different seed
    layer_sizes = [neuron]

    data = train.loc[:, ["x", "y"]].values
    y = np.array([1.0 if v == "A" else 0.0 for v in train.loc[:, "class"].values.tolist()])
    model = run_model(
        data,
        y,
        epochs=epoch,
        layer_sizes = layer_sizes,
        torch_seed=seed
    )
    save_prefix = f"{neuron}_{seed}_{epoch}"

    train_fit = predict(model, train)
    train_fit = [v[0] for v in train_fit]
    train['preds'], train['neuron'], train['seed'], train['epochs'], train['origin'] = train_fit, neuron, seed, epoch, "train"
    # train.to_parquet(f"fits/{save_prefix}_train_fit.parquet.lz4", compression="lz4", index=True )
    # print(f"saved train dataset at fits/{save_prefix}_train_fit.csv with {train.shape} shape")

    # bound_fit, bound = predict_bounds(model, return_data = True)
    # bound_fit = [v[0] for v in bound_fit]
    # print(bound_fit)

    # bound['preds'], bound['neuron'], bound['seed'], bound['epochs'] = bound_fit, neuron, seed, epoch
    # bound.to_parquet(f"fits/{save_prefix}_bound_fit.parquet.lz4", compression="lz4", index=True )

    test_fit = predict(model, test)
    test_fit = [v[0] for v in test_fit]
    # test['preds'], test['neuron'], test['seed'], test['epochs'], test['origin'] = test_fit, neuron, seed, epoch, "test"
    
    ground = [1 if v == "A" else 0 for v in test.loc[:, "class"].values.tolist()]
    # get f1 score 
    f_val = f1_score(test_fit,ground)
    # get accuracy 
    accuracy = accuracy_score(test_fit, ground)

    grid_size = 100
    lower, upper = -10, 10
    x = np.linspace(lower, upper, grid_size)
    D = np.array(list(product(x, x)))
    D = D[D[:,1].argsort()]
    D_tensor = torch.tensor(D, dtype=torch.float32, device = DEVICE)
    Y = (model(D_tensor) > 0.5).int().cpu().detach().numpy().tolist()
    Dpred = pd.DataFrame(np.append(D, np.array(Y).reshape(-1,1), axis = 1), columns = ["x", "y", "preds"])
    Dpred['neuron'], Dpred['seed'], Dpred['epochs'], Dpred['origin'] = neuron, seed, epoch, "truth"
    
    # test.to_parquet(f"fits/{save_prefix}_test_fit.parquet.lz4", compression="lz4", index=True )
    pd.concat([train, Dpred]).reset_index(drop=True).to_parquet(
        f"fits/{save_prefix}_fit.parquet.lz4", compression="lz4", index=True
    )

    return {"neuron": neuron, "epoch": epoch, "seed": seed, "f1": f_val, "acc": accuracy}
