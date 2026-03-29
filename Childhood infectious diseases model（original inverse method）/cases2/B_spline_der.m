function [yy, dy] = B_spline_der(x, y, h)
% 对数据进行排序（B样条需要有序数据）
[x_sorted, sort_idx] = sort(x);
y_sorted = y(sort_idx);

% 设置B样条阶数（k=4为三次样条）
k = 4;

% 生成B样条插值函数
spline = spapi(k, x_sorted, y_sorted);

% 计算一阶导数（关键步骤）
spline_der = fnder(spline, 1);  % 1表示一阶导数

% 生成密集点用于绘制曲线
xx = min(x_sorted):h:max(x_sorted);

% 计算原始B样条插值
yy = fnval(spline, xx);

% 计算一阶导数值
dy = fnval(spline_der, xx);
end