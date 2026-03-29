function [I,R,N] = Inverse_model(t,y,E,dt)

%% 已知参数
Lambda = 3;                    % 新生个体输入率
sigma  = 30/5;                 % 潜伏期转感染率 (约6/月)
gamma  = 30/7;                 % 恢复率 (约4.2857/月)
d      = 1/(75*12);            % 自然死亡率 (1/900 每月)


%% 模型变量赋值
I(1)=y(1);
R(1)=y(2);
N(1)=y(3);

for i=1:length(t)-1
    I(i+1)=I(i)+(sigma*E(i)-gamma*I(i)-d*I(i))*dt;
    R(i+1)=R(i)+(gamma*I(i)-d*R(i))*dt;
    N(i+1)=N(i)+(Lambda-d*N(i))*dt;
end
