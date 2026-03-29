function beta = solve_beta_time_series(E, dE_dt, S, I, N, c, sigma, d, alpha, dt, n)
% 求解β(t)的时间序列
% 输入参数:
%   E: n×T矩阵，各年龄组的潜伏者时间序列
%   dE_dt: n×T矩阵，各年龄组潜伏者的导数时间序列
%   S: n×T矩阵，各年龄组的易感者时间序列  
%   I: n×T矩阵，各年龄组的感染者时间序列
%   N: n×T矩阵，各年龄组的总人口时间序列
%   c: n×n矩阵，接触矩阵
%   sigma: n×1向量，潜伏期到传染期的转换率
%   d: n×1向量，死亡率
%   alpha: n×1向量，年龄转换率
%   dt: 时间步长
%   n: 年龄组数量
% 输出:
%   beta: n×T矩阵，各年龄组的β(t)时间序列

T = size(E, 2); % 时间点数
beta = zeros(n, T); % 初始化β矩阵

for t = 1:T
    % 计算当前时间点的感染力
    force_of_infection = zeros(n, 1);
    for k = 1:n
        for j = 1:n
            if N(j,t) > 0
                force_of_infection(k) = force_of_infection(k) + c(k,j) * I(j,t) / N(j,t);
            end
        end
    end
    
    % 求解第一个年龄组 (k=1) 的β₁(t)
    denominator1 = force_of_infection(1) * S(1,t);
    if denominator1 > 1e-10 % 避免除以0
        beta(1,t) = (dE_dt(1,t) + sigma(1)*E(1,t) + d(1)*E(1,t) + alpha(1)*E(1,t)) / denominator1;
    else
        beta(1,t) = 0; % 如果分母接近0，设置β为0
    end
    
    % 求解其他年龄组 (k=2到n) 的βₖ(t)
    for k = 2:n
        denominator_k = force_of_infection(k) * S(k,t);
        if denominator_k > 1e-10 % 避免除以0
            beta(k,t) = (dE_dt(k,t) - alpha(k-1)*E(k-1,t) + sigma(k)*E(k,t) + d(k)*E(k,t) + alpha(k)*E(k,t)) / denominator_k;
        else
            beta(k,t) = 0; % 如果分母接近0，设置β为0
        end
    end
end

% 对β进行平滑处理（可选，去除数值噪声）
for k = 1:n
    beta(k,:) = smooth(beta(k,:), 5); % 使用5点移动平均
end
end