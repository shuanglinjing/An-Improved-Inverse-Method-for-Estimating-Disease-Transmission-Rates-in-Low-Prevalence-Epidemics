function out = Model(t,y,beta,dt)


%% 已知参数
Lambda = 3;                    % 新生个体输入率
sigma  = 30/5;                 % 潜伏期转感染率 (约6/月)
gamma  = 30/7;                 % 恢复率 (约4.2857/月)
d      = 1/(75*12);            % 自然死亡率 (1/900 每月)


%% 模型变量赋值
S(1)=y(1);
E(1)=y(2);
I(1)=y(3);
R(1)=y(4);
N(1)=S(1)+E(1)+I(1)+R(1);

for i=1:length(t)-1
    S(i+1)=S(i)+(Lambda-beta(i)*S(i)*I(i)/N(i)-d*S(i))*dt;
    E(i+1)=E(i)+(beta(i)*S(i)*I(i)/N(i)-sigma*E(i)-d*E(i))*dt;
    I(i+1)=I(i)+(sigma*E(i)-gamma*I(i)-d*I(i))*dt;
    R(i+1)=R(i)+(gamma*I(i)-d*R(i))*dt;
    N(i+1)=N(i)+(Lambda-d*N(i))*dt;
end
out=[S;E;I;R];

% S(1)=y(1);
% E(1)=y(2);
% I(1)=y(3);
% R(1)=y(4);
% 
% %% Total population
% N=(S+E+I+R);
% %% S
% dS=Lambda-beta(ceil(t))*S*I/N-d*S;
% %% E
% dE=beta(t)*S*I/N-sigma*E-d*E;
% %% I
% dI=sigma*E-gamma*I-d*I;
% %% R
% dR=gamma*I-d*R;
% 
% out=[dS;dE;dI;dR];