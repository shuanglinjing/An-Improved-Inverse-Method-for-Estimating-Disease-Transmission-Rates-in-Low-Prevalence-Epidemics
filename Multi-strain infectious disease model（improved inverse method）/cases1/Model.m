function out = Model(t,y,beta_A,beta_B,dt)


%% 已知参数
Lambda=(7230000/1000)*8.2/52;
sigma=7/2;
gamma=1;
delta=1/52;
d=1/(85*52);


%% 模型变量赋值
S(1)=y(1);
E_A(1)=y(2);
E_B(1)=y(3);
I_A(1)=y(4);
I_B(1)=y(5);
R(1)=y(6);
N(1)=S(1)+E_A(1)+I_A(1)+E_B(1)+I_B(1)+R(1);

for i=1:length(t)-1
    S(i+1)=S(i)+(Lambda-beta_A(i)*S(i)*I_A(i)/N(i)-beta_B(i)*S(i)*I_B(i)/N(i)-d*S(i)+delta*R(i))*dt;
    E_A(i+1)=E_A(i)+(beta_A(i)*S(i)*I_A(i)/N(i)-sigma*E_A(i)-d*E_A(i))*dt;
    E_B(i+1)=E_B(i)+(beta_B(i)*S(i)*I_B(i)/N(i)-sigma*E_B(i)-d*E_B(i))*dt;
    I_A(i+1)=I_A(i)+(sigma*E_A(i)-gamma*I_A(i)-d*I_A(i))*dt;
    I_B(i+1)=I_B(i)+(sigma*E_B(i)-gamma*I_B(i)-d*I_B(i))*dt;
    R(i+1)=R(i)+(gamma*I_A(i)+gamma*I_B(i)-delta*R(i)-d*R(i))*dt;
    N(i+1)=S(i+1)+E_A(i+1)+E_B(i+1)+I_A(i+1)+I_B(i+1)+R(i+1);
end

out=[S;E_A;E_B;I_A;I_B;R];