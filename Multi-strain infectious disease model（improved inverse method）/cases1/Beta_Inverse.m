function [Beta_A,Beta_B,new_cases_A,new_cases_B] = Beta_Inverse(time,dt,New_Cases_A,New_Cases_B,n)

New_Cases_A=New_Cases_A+1e-1;
New_Cases_B=New_Cases_B+1e-1;

t=1:dt:n;
[YY_A, dy_A] = B_spline_der(time,log(New_Cases_A),dt);
[YY_B, dy_B] = B_spline_der(time,log(New_Cases_B),dt);
yy_der_A=exp(YY_A).*dy_A;
yy_der_B=exp(YY_B).*dy_B;
yy_A=exp(YY_A);
yy_B=exp(YY_B);

%% 计算E(t)
sigma=7/2;
d=1/(85*52);
E_A=yy_A/sigma;
E_B=yy_B/sigma;
E_der_A=yy_der_A/sigma;
E_der_B=yy_der_B/sigma;

%% 求解离散逆方程
y0 =[New_Cases_A(1),New_Cases_B(1),7230000*0.58,7230000]; %初值
y= Inverse_model([1:dt:n],y0,E_A,E_B,dt);

I_A=y(1,:); 
I_B=y(2,:);
R=y(3,:);
N=y(4,:);
S=N-I_A-I_B-E_A-E_B-R;


%% 计算\beta(t)
for i=1:length([1:dt:n])
    beta_A(i)=max(0,(E_der_A(i)+sigma*E_A(i)+d*E_A(i))*N(i)/(S(i)*I_A(i)));
    beta_B(i)=max(0,(E_der_B(i)+sigma*E_B(i)+d*E_B(i))*N(i)/(S(i)*I_B(i)));
end
Beta_A=beta_A(1:1/dt:length(t));
Beta_B=beta_B(1:1/dt:length(t));

%% 通过求解微分方程验证

y00 =[7230000*0.42,E_A(1),E_B(1),New_Cases_A(1),New_Cases_B(1),7230000*0.58]; %初值
out = Model([1:dt:n],y00,beta_A,beta_B,dt);
new_cases_A=sigma*out(2,1:1/dt:length(t));
new_cases_B=sigma*out(3,1:1/dt:length(t));