function out = Inverse_model(t,y,E,dt)

K=size(E,1);
%% 已知参数
Lambda=(1374620000/1000)*12.07/12;
sigma=ones(1,K)*30/2;
gamma=ones(1,K)*30/7;
delta=ones(1,K)*1/12;
d1=1/(80*12);d2=1/(75*12);d3=1/(70*12);d4=1/(65*12);d5=1/(60*12);d6=1/(55*12);d7=1/(50*12);
d8=1/(45*12);d9=1/(40*12);d10=1/(35*12);d11=1/(30*12);d12=1/(25*12);d13=1/(20*12);d14=1/(15*12);
d15=1/(10*12);d16=1/(5*12);
d=[d1,d2,d3,d4,d5,d6,d7,d8,d9,d10,d11,d12,d13,d14,d15,d16];

%% 老化率
alpha1=1/(5*12);alpha2=1/(5*12);alpha3=1/(5*12);alpha4=1/(5*12);alpha5=1/(5*12);alpha6=1/(5*12);alpha7=1/(5*12);
alpha8=1/(5*12);alpha9=1/(5*12);alpha10=1/(5*12);alpha11=1/(5*12);alpha12=1/(5*12);alpha13=1/(5*12);alpha14=1/(5*12);
alpha15=1/(5*12);alpha16=0;
alpha=[alpha1,alpha2,alpha3,alpha4,alpha5,alpha6,alpha7,alpha8,alpha9,alpha10,alpha11,alpha12,alpha13,alpha14,alpha15,alpha16];


%% 模型变量赋值
I(1:16,1)=y(1:16);
R(1:16,1)=y(17:32);
N(1:16,1)=y(33:48);

for i = 1 : length(t)-1
    % 更新I_1
    I(1, i+1) = I(1, i) + (sigma(1)*E(1, i) - gamma(1)*I(1, i) - d(1)*I(1, i) - alpha(1)*I(1, i)) * dt;  
    % 更新I_k (k=2到16)
    for k = 2 : K
        I(k, i+1) = I(k, i) + (alpha(k-1)*I(k-1, i) + sigma(k)*E(k, i) ...
            - gamma(k)*I(k, i) - d(k)*I(k, i) - alpha(k)*I(k, i)) * dt;
    end 
    % 更新R_1
    R(1, i+1) = R(1, i) + (gamma(1)*I(1, i) - d(1)*R(1, i) - alpha(1)*R(1, i) - delta(1)*R(1, i)) * dt;
    % 更新R_k (k=2到16)
    for k = 2 : K
        R(k, i+1) = R(k, i) + (alpha(k-1)*R(k-1, i) + gamma(k)*I(k, i) ...
            - d(k)*R(k, i) - alpha(k)*R(k, i) - delta(k)*R(k, i)) * dt;
    end  
    % 更新N_1
    N(1, i+1) = N(1, i) + (Lambda - d(1)*N(1, i) - alpha(1)*N(1, i)) * dt;  
    % 更新N_k (k=2到16)
    for k = 2 : K
        N(k, i+1) = N(k, i) + (alpha(k-1)*N(k-1, i) - d(k)*N(k, i) - alpha(k)*N(k, i)) * dt;
    end
end

out=[I;R;N];