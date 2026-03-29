function yy=B_spline(x,y,h)

% 对数据进行排序（B样条需要有序数据）
[x_sorted, sort_idx] = sort(x);
y_sorted = y(sort_idx);

% 设置B样条阶数（k=4为三次样条，k=3为二次）
k = 4;

% 生成B样条插值函数
spline = spapi(k, x_sorted, y_sorted);

% 生成密集点用于绘制曲线
xx=min(x_sorted):h:max(x_sorted);
yy = fnval(spline, xx);