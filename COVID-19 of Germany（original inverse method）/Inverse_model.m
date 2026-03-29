function out = Inverse_model(t,y,E_valid,t_valid)

%% 已知参数
Lambda=(83155031/1000)*9.3/365;
rho=0.6; 
sigma=1/5.2;
gammaA=1/8;
gammaI=1/14;
% theta=0.55;
% delta=0.55;
mu=0.0044;
d=1/(81*365);
%E = interp1(time, k, t, 'pchip', 'extrap');
%E=k(ceil(t));
% 找最接近值的下标
[~, idx] = min(abs(t_valid - t)); 
E=E_valid(idx);

%% 模型变量赋值
A=y(1);
I=y(2);
R=y(3);
N=y(4);
dA=rho*sigma*E-gammaA*A-d*A;
dI=(1-rho)*sigma*E-gammaI*I-d*I;
dR=gammaA*A+(1-mu)*gammaI*I-d*R;
dN=Lambda-d*N-mu*gammaI*I;
out=[dA;dI;dR;dN];
end