function [Beta,new_cases] = Beta_Inverse(time,dt,New_Cases,n,nan_idx)

%New_Cases=New_Cases;
[YY, dy] = B_spline_der(time,log(New_Cases),dt);
yy_der=exp(YY).*dy;
yy=exp(YY);

%% 计算E(t)
sigma=1/5.2;
rho=0.6; 
d=1/(81*365);
theta=0.55;
delta=0.55;
E=yy/((1-rho)*sigma);
E_der=yy_der/((1-rho)*sigma);

% 生成完整时间向量
t_full = [1:dt:n];
% 找到 t_full 中 等于 nan_idx 的点，全部删除
is_nan = ismember(t_full, nan_idx);  
t_valid = t_full(~is_nan);  % 有效时间（跳过了所有无定义点）
E_valid = E(~is_nan);
E_der_valid = E_der(~is_nan);

%% 求解离散逆方程
y0 =[rho*sigma*E(1),(1-rho)*sigma*E(1),0,83155031]; %初值
[t,y] = ode45(@Inverse_model,t_valid,y0,[],E_valid,t_valid);

A=y(:,1);
I=y(:,2);
R=y(:,3);
N=y(:,4);
S=N-I-A-E_valid'-R;

%% 计算\beta(t)
for i=1:length(t_valid)
    beta_valid(i)=max(0,(E_der_valid(i)+sigma*E_valid(i)+d*E_valid(i))*N(i)/(S(i)*(I(i)+delta*A(i)+theta*E_valid(i))));
end
Beta_full = interp1(t_valid, beta_valid, t_full, 'linear', 'extrap');


%% 通过求解微分方程验证
y00 =[83155031,E(1),rho*sigma*E(1),(1-rho)*sigma*E(1),0]; %初值
[t,Y] = ode45(@Model,t_valid,y00,[],beta_valid,t_valid);
new_cases_valid=(1-rho)*sigma*Y(:,2);
new_cases_full = interp1(t_valid, new_cases_valid, t_full, 'linear', 'extrap');

% for idx = nan_idx
%     [~, pos] = min(abs(t_full - idx));
%     Beta_full(pos) = NaN;
%     new_cases_full(pos) = NaN;
% end

Beta=Beta_full(1:1/dt:end);
new_cases=new_cases_full(1:1/dt:end);
end