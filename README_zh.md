# Weighted IPGS 中文使用说明

沿用[武汉大学 IPGS](https://github.com/whuinsar/IPGS) 的参数设置、主程序和分模块计算方式。在原始四方向相位梯度堆叠基础上，增加相干性加权、距离归一化和联合加权。

## 1. 运行示例

使用 MATLAB 和 Image Processing Toolbox。将当前目录切换到仓库根目录，运行以下命令。示例在临时目录生成两对合成数据，不依赖 GAMMA 或实际影像。

```matlab
[r,folder] = demo_ipgs();
imagesc(r.ph_grad_results); axis image; colorbar
test_ipgs
```

## 2. 准备数据

每条轨道单独处理，所有栅格需完成配准并具有相同尺寸。行对应方位向，列对应距离向。默认数据目录为 Input_data/data。

| 路径示例 | 文件要求 |
| --- | --- |
| lonlat.mat | 经纬度矩阵 lon、lat，单位为度，由矩阵尺寸确定行列数 |
| diff/20240102_20240114.diff.ml.sm | 大端 float32，逐行存储，复数实虚部交错 |
| cc/20240102_20240114.ml.smcc | 大端 float32，逐行存储，相干性范围为 0 至 1 |

文件名的日期部分采用 YYYYMMDD_YYYYMMDD。可通过 p.interferogram 和 p.coherence 修改后缀。默认扫描所有匹配文件，需要相干性的模式会检查日期对是否一致。设置 p.manifest 可指定两列文件名清单，每行依次填写干涉图和相干图文件名，用空格分隔。

已有雷达网格经纬度时可直接使用。若从 GAMMA 查找表生成，请参考[英文说明](README.md)中的 ipgs_get_lonlat 示例。检查覆盖范围后再保存坐标文件。若需裁剪，所有输入必须同步裁剪。

## 3. 设置参数并执行

编辑 ipgs_parms_set.m 后直接运行 ipgs_processing_main，或在命令窗口中单独设置参数。

```matlab
p = ipgs_parms_set();
p.method = 'joint';
p.step = 3;
p.threshold = 0.2;
p.window = [7 7];
r = ipgs_processing_main(p);
ipgs_map(r,[0.0001 0.0001]);  % 可选，经度和纬度采样间距，单位为度
```

| p.method | 算法 | 需要相干图 |
| --- | --- | --- |
| plain | 原始四方向相位梯度累加 | 否 |
| coherence | 相干性加权 | 是 |
| distance | 按端点水平距离归一化 | 否 |
| joint | 相干性与距离联合加权，默认 | 是 |

步长是中心至单侧端点的像元偏移。相干性模式要求中心和两端均高于阈值，权重取两端均值。未通过筛选的样本贡献为零，复数零值不会单独触发掩膜。距离模式使用两端的水平距离，单位为千米。每个方向先累加带符号的缠绕相位差，再做中值滤波，最后计算四方向均方根。保留循环移位和中值滤波零填充，判读时注意图幅边缘。

投影坐标保持雷达网格原有的行列顺序，投影原点取首个像元。

## 4. 查看成果

默认写入 Results 下按方法和步长命名的目录。同名运行会覆盖已有文件，比较不同阈值或窗口时请更改 p.output。

- ph_grad_step_N.mat 保存四方向滤波前的累积量。
- ph_grad_results.mat 保存原始均方根 rmsGrid、显示指数 ph_grad_results、干涉对和参数。未使用距离归一化的模式的均方根单位为 rad，距离模式为 rad/km。
- ph_grad_results.png 为雷达坐标预览。默认截断上限为 5 ×（均值 + 3 × 样本标准差），随后进行场景内归一化和伽马增强。
- ipgs_map 另生成地理网格 MAT、PNG 和 KML。打开 KML 时保持对应 PNG 在同一目录。线性插值可能跨越内部空洞，地理预览仅用于展示。

## 贡献者

**Bin Feng**、**Menghua Li** 和 **Size Chen** 共同构思并设计了加权 IPGS 方法。**Bin Feng** 与 **Size Chen** 共同负责 MATLAB 应用程序的开发与完善。

## 致谢与引用

感谢[武汉大学 InSAR 团队](https://github.com/whuinsar/IPGS)公开原始 IPGS 实现。引用本软件时请参阅 [CITATION.cff](CITATION.cff)，基础方法请引用 Zhang 等（2024）的原始论文。

[测试说明](VALIDATION.md) · [原始 IPGS 论文](https://doi.org/10.1007/s10346-024-02263-3)
