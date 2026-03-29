function [Beta,new_cases] = Beta_Inverse(time,dt,New_Cases,n)

New_Cases=New_Cases+1e-3;
t=1:dt:n;
[YY, dy] = B_spline_der(time,log(New_Cases),dt);
yy_der=exp(YY).*dy;
yy=exp(YY);

%% 计算E(t)
sigma=30/3;
g=1/(15*12);
d=1/(75*12);
E=yy/sigma;
E_der=yy_der/sigma;


%% 求解离散逆方程
y0 =[New_Cases(1),0,42840000-42840000*8963/41524,42840000]; %初值
y= Inverse_model([1:dt:n],y0,E,dt);

I=y(1,:); 
R=y(2,:);
A=y(3,:);
N=y(4,:);
S=N-I-E-R-A;


%% 计算\beta(t)
% for i=1:length([1:dt:n])
%     beta(i)=max(0,-(S_der(i)-(Lambda-(g+d)*S(i)))*N(i)/(S(i)*I(i)));
% end

for i=1:length([1:dt:n])
    beta(i)=max(0,(E_der(i)+sigma*E(i)+d*E(i)+g*E(i))*N(i)/(S(i)*I(i)));
end
Beta=beta(1:1/dt:length(t));

%% 通过求解微分方程验证
y00 =[42840000*8963/41524,E(1),New_Cases(1),0,42840000-42840000*8963/41524]; %初值
out = Model([1:dt:n],y00,beta,dt);
new_cases=sigma*out(2,1:1/dt:length(t));