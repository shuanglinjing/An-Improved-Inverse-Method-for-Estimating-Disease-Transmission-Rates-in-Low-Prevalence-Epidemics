% 清除工作区并关闭所有图形窗口
clear; close all; clc;

%% 参数设置
Lambda = 3;                    % 新生个体输入率
sigma  = 30/5;                 % 潜伏期转感染率 (约6/月)
gamma  = 30/7;                 % 恢复率 (约4.2857/月)
d      = 1/(75*12);            % 自然死亡率 (1/900 每月)
beta_fun = @(t) 40 * (2 + 0.3*sin(2*pi*t/12 + 6) + 0.3*cos(2*pi*t/6 + 2));


% 初始条件
S0 = 60; E0 = 1; I0 = 1; R0 = 938;

% 扩散系数 (需根据实际指定，此处设为0.1)
sigma1 = 0.001; sigma2 = 0.001; sigma3 = 0.001; sigma4 = 0.001;

%% 时间离散
T = 120;             % 模拟总时长 (月)
dt = 0.01;           % 时间步长 (月)
t = 0:dt:T;          % 时间网格
Nt = length(t);

%% 确定性模型求解（ODE）
ode_fun = @(t, y) SEIR_ode(t, y, Lambda, sigma, gamma, d, beta_fun);
y0 = [S0; E0; I0; R0];
[t_ode, y_ode] = ode45(ode_fun, t, y0);
S_ode = y_ode(:,1);
E_ode = y_ode(:,2);
I_ode = y_ode(:,3);
R_ode = y_ode(:,4);


%% 随机模拟 (SDE) – Euler-Maruyama 方法
num_sims = 1000;                % 模拟次数

% 设置随机数种子以保证可重复性 (可选)
rng(2024);

% 循环模拟
for sim = 1:num_sims
    % 当前模拟的轨迹存储
    S_traj = zeros(1, Nt);
    E_traj = zeros(1, Nt);
    I_traj = zeros(1, Nt);
    R_traj = zeros(1, Nt);
    S_traj(1) = S0; E_traj(1) = E0; I_traj(1) = I0; R_traj(1) = R0;
    
    % 当前状态
    y = [S0; E0; I0; R0];
    
    for j = 1:Nt-1
        S = y(1); E = y(2); I = y(3); R = y(4);
        N = S + E + I + R;   % 总人口
        
        beta_val = beta_fun(t(j));
        
        % 生成独立Wiener增量
        dW1 = sqrt(dt) * randn;
        dW2 = sqrt(dt) * randn;
        dW3 = sqrt(dt) * randn;
        dW4 = sqrt(dt) * randn;
        
        % 漂移项 (确定性部分)
        dS_det = (Lambda - beta_val * S * I / N - d * S) * dt;
        dE_det = (beta_val * S * I / N - (sigma + d) * E) * dt;
        dI_det = (sigma * E - (gamma + d) * I) * dt;
        dR_det = (gamma * I - d * R) * dt;
        
        % 扩散项 (随机部分)
        dS_sto = sigma1 * S * dW1;
        dE_sto = sigma2 * E * dW2;
        dI_sto = sigma3 * I * dW3;
        dR_sto = sigma4 * R * dW4;
        
        % 更新状态
        y_new = y + [dS_det + dS_sto; dE_det + dE_sto; dI_det + dI_sto; dR_det + dR_sto];
        
        % 强制非负 (避免数值问题)
        %y_new = max(y_new, 0);
        y = y_new;
        
        % 保存当前时刻值
        S_traj(j+1) = y(1);
        E_traj(j+1) = y(2);
        I_traj(j+1) = y(3);
        R_traj(j+1) = y(4);
    end
    
    % 累加和与平方和

    SS_traj(sim,:) = S_traj;
    EE_traj(sim,:) = E_traj;
    II_traj(sim,:) = I_traj;
    RR_traj(sim,:) = R_traj;

end

save data_stochastic_simulation;

dtt=0.1;

New_cases=sigma*EE_traj(:,1:1/dtt:end);
New_cases_mean=sigma*mean(EE_traj(:,1:1/dtt:end));

betaF=beta_fun(t);
beta=betaF(1:1/dtt:end);


fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(1,2,[.1 .08],[.13 .06],[.07 .03]);

axes(ha(1));
plot(t(1:1/dtt:end), beta,  'b', 'LineWidth', 2);
ylim([60,105])
xlim([0,120])
ylabel('Assumed transmission rate')
xlabel('Time')
title('(A)')
set(gca,'FontSize',15)
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框

axes(ha(2));
h1=plot(t(1:1/dtt:end), New_cases(1,:),  'Color', [0.7 0.7 0.7], 'LineWidth', 0.1);
hold on;
plot(t(1:1/dtt:end), New_cases(2:num_sims,:),  'Color', [0.7 0.7 0.7], 'LineWidth', 0.1);
hold on;
% plot(t(1:1/dtt:end), sigma*E_ode(1:1/dtt:end), 'b-', 'LineWidth', 2, 'DisplayName', 'ODE (确定性)');
% hold on;
h2=plot(t(1:1/dtt:end), New_cases_mean, 'r-', 'LineWidth', 1.5);
ylabel('Assumed new cases')
xlabel('Time')
title('(B)')
%ylim([0,12])
xlim([0,120])
h=legend([h1,h2],{'1000 stochastic simulations','The mean of 1000 stochastic simulations'});
set(h,'box','off');
set(gca,'FontSize',15)
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框


%% 辅助函数：SEIR确定性模型ODE
function dydt = SEIR_ode(t, y, Lambda, sigma, gamma, d, beta)
    S = y(1);
    E = y(2);
    I = y(3);
    R = y(4);
    N = S + E + I + R;

    beta_t = beta(t);
    infection = beta_t * S * I / N;
    
    dS = Lambda - infection - d * S;
    dE = infection - (sigma + d) * E;
    dI = sigma * E - (gamma + d) * I;
    dR = gamma * I - d * R;
    
    dydt = [dS; dE; dI; dR];
end

%print(['fig2','.eps'],'-depsc','-r600');