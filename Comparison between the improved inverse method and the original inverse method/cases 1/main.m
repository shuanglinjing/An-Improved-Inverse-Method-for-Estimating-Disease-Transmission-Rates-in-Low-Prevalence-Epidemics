clc
clear
%% 通过求解微分方程生成实际数据
y0 =[60,1,1,938]; %初值
dt=0.01;
dtt=0.1;%输出步长
n=12*10;
time=0:dt:n;
beta_fun = @(t) 40 * (2 + 0.3*sin(2*pi*t/12 + 6) + 0.3*cos(2*pi*t/6 + 2));
beta=beta_fun(time);

sigma=30/5;
load('data_stochastic_simulation','EE_traj');
new_cases=sigma*EE_traj(:,1:1/dt:end);

for i=1:size(new_cases,1)
    [YY1] = B_spline([0:1:n],log(new_cases(i,:)),dt);
    yy1(i,:)=exp(YY1);
    
    [YY2] = B_spline([0:1:n],new_cases(i,:),dt);
    yy2(i,:)=YY2;
end

E1=yy1/sigma;
E2=yy2/sigma;


%% 求解离散逆方程
for i=1:size(new_cases,1)
    beta_Inverse1(i,:) = Beta_Inverse(time,E1(i,:),dt,y0);
    beta_Inverse2(i,:) = Beta_Inverse(time,E2(i,:),dt,y0);
    
    out1 = Model(time,y0,beta_Inverse1(i,:),dt);
    out2 = Model(time,y0,beta_Inverse2(i,:),dt);
    new_cases1(i,:)=sigma*out1(2,1:1/dtt:end);
    new_cases2(i,:)=sigma*out2(2,1:1/dtt:end);
end


[fy1,fx1,Mean1]= modelCI(time(1:1/dtt:end),new_cases1');%new cases(Mean and confidence interval)
[fy2,fx2,Mean2]= modelCI(time(1:1/dtt:end),new_cases2');%new cases(Mean and confidence interval)
[fy_beta1,fx_beta1,Mean_beta1]= modelCI(time,beta_Inverse1');%transmission rate(Mean and confidence interval)
[fy_beta2,fx_beta2,Mean_beta2]= modelCI(time,beta_Inverse2');%transmission rate(Mean and confidence interval)


MAE_beta1=sum(abs(mean(beta_Inverse1)-beta))/length(beta)
MAE_beta2=sum(abs(mean(beta_Inverse2)-beta))/length(beta)
 
MAE_cases1=sum(abs(sigma*out1(2,:)-sigma*mean(EE_traj)))/length(sigma*mean(EE_traj))
MAE_cases2=sum(abs(sigma*out2(2,:)-sigma*mean(EE_traj)))/length(sigma*mean(EE_traj))

save data;

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(2,2,[.11 .08],[.075 .035],[.07 .03]);

axes(ha(1));
H_F1=fill(fx_beta1/100,fy_beta1,'r');
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time(1:1/dtt:end),beta(1:1/dtt:end),'b-','LineWidth',2.5)
hold on
plot(time(1:1/dtt:end),Mean_beta1(1:1/dtt:end),'r-','LineWidth',1.5)
ylim([60,160])
xlim([0,120])
ylabel('Transmission rate')
xlabel('Time')
title('(A) Improved Discrete Inverse Method')
h=legend('95% CI','Assumed transmission rate','Estimated transmission rate');
set(h,'box','off');
set(gca,'FontSize',15)
ax=gca;
alpha(0.3);
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框

axes(ha(2));
H_F1=fill(fx_beta2/100,fy_beta2,'r');
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time(1:1/dtt:end),beta(1:1/dtt:end),'b-','LineWidth',2.5)
hold on
plot(time(1:1/dtt:end),Mean_beta2(1:1/dtt:end),'r-','LineWidth',1.5)
ylim([60,160])
xlim([0,120])
ylabel('Transmission rate')
xlabel('Time')
title('(B) Discrete Inverse Method')
h=legend('95% CI','Assumed transmission rate','Estimated transmission rate');
set(h,'box','off');
set(gca,'FontSize',15)
ax=gca;
alpha(0.3);
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框

% 在原图上添加矩形框，指示放大区域
rectangle('Position', [45, 60, 20, 100], 'EdgeColor', 'k', 'LineWidth', 1.5, 'LineStyle', '--');

% 创建图中图（inset axes）
inset_axes = axes('Position', [0.65, 0.65, 0.25, 0.25]);  % 位置和大小 [左, 下, 宽, 高]（归一化单位）
hold on;

% 在图中图内绘制相同的数据（仅显示指定范围）
% 填充置信区间
H_F1_inset = fill(fx_beta2/100, fy_beta2, 'r');
set(H_F1_inset, 'LineStyle', 'none');
alpha(0.3);  % 设置透明度（作用于当前轴）

% 绘制两条曲线
plot(time(1:1/dtt:end), beta(1:1/dtt:end), 'b-', 'LineWidth', 2.5);
plot(time(1:1/dtt:end), Mean_beta2(1:1/dtt:end), 'r-', 'LineWidth', 1.5);

% 设置图中图的坐标轴范围
xlim([45, 65]);
ylim([0, 350]);
box on;


axes(ha(3));
H_F1=fill(fx1/10,fy1,[1 0.075 0.65]);
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time(1:1/dt:end),mean(new_cases),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
plot(time(1:1/dtt:end),Mean1,'Color',[1 0.075 0.65],'LineWidth',2)
xlim([0,120])
ylim([0,40])
ylabel('New cases')
xlabel('Time')
title('(C) Improved Discrete Inverse Method')
h=legend('95% CI','Assumed new cases','Estimated new cases');
set(h,'box','off');
set(gca,'FontSize',15)
ax=gca;
alpha(0.3);
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框

axes(ha(4));
H_F1=fill(fx2/10,fy2,[1 0.075 0.65]);
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time(1:1/dt:end),mean(new_cases),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
plot(time(1:1/dtt:end),Mean2,'Color',[1 0.075 0.65],'LineWidth',2)
xlim([0,120])
ylim([0,40])
ylabel('New cases')
xlabel('Time')
title('(D) Discrete Inverse Method')
h=legend('95% CI','Assumed new cases','Estimated new cases');
set(h,'box','off');
set(gca,'FontSize',15)
ax=gca;
alpha(0.3);
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框

%print(['fig3','.eps'],'-depsc','-r600');


