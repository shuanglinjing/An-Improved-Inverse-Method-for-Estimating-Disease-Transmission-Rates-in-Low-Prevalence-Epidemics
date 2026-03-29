function beta = solve_beta_time_series(E, dE_dt, S, I, N, C, sigma, d, alpha, t, n)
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


for i = 1:length(t)
    % 计算当前时间点的感染力
    force_of_infection = zeros(n, 1);
    for k = 1:n
        for j = 1:n
            force_of_infection(k) = force_of_infection(k) + C(k,j) * I(j,i) / N(j,i);
        end
    end
    
    % 求解第一个年龄组 (k=1) 的β₁(t)
    denominator1 = force_of_infection(1) * S(1,i);
    beta(1,i) = max(0,(dE_dt(1,i) + sigma(1)*E(1,i) + d(1)*E(1,i) + alpha(1)*E(1,i)) / denominator1);
    
    % 求解其他年龄组 (k=2到n) 的βₖ(t)
    for k = 2:n
        denominator_k = force_of_infection(k) * S(k,i);
        beta(k,i) = max(0,(dE_dt(k,i) - alpha(k-1)*E(k-1,i) + sigma(k)*E(k,i) + d(k)*E(k,i) + alpha(k)*E(k,i)) / denominator_k);
    end
end

end
