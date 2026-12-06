import pickle
import sys
import unittest
from pathlib import Path

import numpy as np
import torch


# 项目根目录用于定位数据、模型和本地 C++ 扩展。
PROJECT_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT_ROOT))

from insertion import random_insertion


class ReproductionSmokeTest(unittest.TestCase):
    """验证论文评估所需的 GPU、数据、权重和插入算子均可使用。"""

    def test_cuda_is_available(self):
        """确认指定的 PyTorch CUDA 环境可以访问 NVIDIA GPU。"""
        self.assertTrue(torch.cuda.is_available())
        self.assertEqual(torch.version.cuda, "11.3")

    def test_dataset_can_be_loaded(self):
        """加载一个测试实例并核对 1000 节点数据的基本形状。"""
        dataset_path = PROJECT_ROOT / "data" / "vrp" / "vrp1000_test_seed1234.pkl"
        with dataset_path.open("rb") as dataset_file:
            dataset = pickle.load(dataset_file)

        depot, customers, demands, capacity = dataset[0]
        self.assertEqual(np.asarray(depot).shape, (2,))
        self.assertEqual(np.asarray(customers).shape, (1000, 2))
        self.assertEqual(np.asarray(demands).shape, (1000,))
        self.assertGreater(capacity, 0)

    def test_pretrained_partition_models_can_be_loaded(self):
        """在 CPU 上读取 RL 与 SL 划分模型，验证关键权重字段存在。"""
        rl_checkpoint = torch.load(
            PROJECT_ROOT / "pretrained" / "hlgp_rl" / "best-model.pth",
            map_location="cpu",
        )
        sl_checkpoint = torch.load(
            PROJECT_ROOT / "pretrained" / "hlgp_sl" / "best-model.pth",
            map_location="cpu",
        )

        self.assertIn("glb_part_model_state_dict", rl_checkpoint)
        self.assertIn("loc_part_model_state_dict", rl_checkpoint)
        self.assertIn("part_model_state_dict", sl_checkpoint)

    def test_random_insertion_extension(self):
        """用单位正方形验证 Windows C++ 扩展能生成完整闭环路径。"""
        points = np.asarray(
            [[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]],
            dtype=np.float32,
        )
        order = np.arange(points.shape[0], dtype=np.uint32)

        route, cost = random_insertion(points, order)

        self.assertCountEqual(route.tolist(), order.tolist())
        self.assertAlmostEqual(cost, 4.0, places=6)


if __name__ == "__main__":
    unittest.main()
