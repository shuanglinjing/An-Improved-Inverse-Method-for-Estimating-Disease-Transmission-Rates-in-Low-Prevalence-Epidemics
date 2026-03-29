function out = Model(t,y,beta_valid,t_valid)
%% 已知参数
Lambda=(83155031/1000)*9.3/365;
rho=0.6; 
sigma=1/5.2;
gammaA=1/8;
gammaI=1/14;
theta=0.55;
delta=0.55;
mu=0.0044;
d=1/(81*365);
%beta=k(ceil(t));
%beta = interp1(time, k, t, 'pchip', 'extrap');
% 找最接近值的下标
[~, idx] = min(abs(t_valid - t)); 
beta=beta_valid(idx);

%% 模型变量赋值
S=y(1);
E=y(2);
A=y(3);
I=y(4);
R=y(5);
N=S+E+A+I+R;

dS=Lambda-beta*S*(theta*E+delta*A+I)/N-d*S;
dE=beta*S*(theta*E+delta*A+I)/N-sigma*E-d*E;
dA=rho*sigma*E-gammaA*A-d*A;
dI=(1-rho)*sigma*E-gammaI*I-d*I;
dR=gammaA*A+(1-mu)*gammaI*I-d*R;
out=[dS;dE;dA;dI;dR];
end