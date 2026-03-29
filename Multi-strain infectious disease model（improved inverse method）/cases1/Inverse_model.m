function out = Inverse_model(t,y,E_A,E_B,dt)


%% 已知参数
Lambda=(7230000/1000)*8.2/52;
sigma=7/2;
gamma=1;
delta=1/52;
d=1/(85*52);


%% 模型变量赋值
I_A(1)=y(1);
I_B(1)=y(2);
R(1)=y(3);
N(1)=y(4);

for i=1:length(t)-1
    I_A(i+1)=I_A(i)+(sigma*E_A(i)-gamma*I_A(i)-d*I_A(i))*dt;
    I_B(i+1)=I_B(i)+(sigma*E_B(i)-gamma*I_B(i)-d*I_B(i))*dt;
    R(i+1)=R(i)+(gamma*I_A(i)+gamma*I_B(i)-delta*R(i)-d*R(i))*dt;
    N(i+1)=N(i)+(Lambda-d*N(i))*dt;
end

out=[I_A;I_B;R;N];