function beta_Inverse = Beta_Inverse(time,E,dt,y0)

%% 求解离散逆方程

y0_Inverse =[y0(3:4),sum(y0)]; %初值
[I,R,N]=Inverse_model(time,y0_Inverse,E,dt);
S=N-I-E-R;

%% 计算\beta(t)
Lambda=3;
d=1/(75*12);
for i=1:length(time)-1
    beta_Inverse(i)=max(0,((Lambda-d*S(i))*dt-(S(i+1)-S(i)))*N(i)/(S(i)*I(i)*dt));
end
beta_Inverse(length(time))=beta_Inverse(length(time)-1);