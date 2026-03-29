clc
clear
%% 实际数据
[AA,BB]=xlsread('FlunetData_China_Hong_Kong.xlsx');
% 处理NaN值：将NaN替换为0
AA_processed = AA(1:259,:);
AA_processed(isnan(AA_processed)) = 0;
% 执行列操作
% 第4列加到第7列
Flu_cases_A = sum(AA_processed(:,4:8),2);

% 第8列加到第10列  
Flu_cases_B = sum(AA_processed(:,9:11),2);

%% 用泊松分布生成NN组新的数据
NN=1000;
for i=1:length(Flu_cases_B)
    New_Cases_A(:,i)=random('Poisson',Flu_cases_A(i),1,NN);
    New_Cases_B(:,i)=random('Poisson',Flu_cases_B(i),1,NN);
end

n=length(Flu_cases_B);
time=[1:1:n];%月数
dt=0.001;
t=1:dt:n;

for j=1:NN
    [beta_A,beta_B,new_cases_P_A,new_cases_P_B] = Beta_Inverse(time,dt,New_Cases_A(j,:),New_Cases_B(j,:),n);
    New_beta_A(j,:)=beta_A;
    New_beta_B(j,:)=beta_B;
    Cases_P_A(j,:)=new_cases_P_A;
    Cases_P_B(j,:)=new_cases_P_B;
end

[fy1_A,fx1_A,Mean1_A]= modelCI(time,Cases_P_A');%new cases(Mean and confidence interval)
[fy1_B,fx1_B,Mean1_B]= modelCI(time,Cases_P_B');%new cases(Mean and confidence interval)
[fy2_A,fx2_A,Mean2_A]= modelCI(time,New_Cases_A');%new cases(Mean and confidence interval)
[fy2_B,fx2_B,Mean2_B]= modelCI(time,New_Cases_B');%new cases(Mean and confidence interval)
[fy_beta1_A,fx_beta1_A,Mean_beta1_A]= modelCI(time,New_beta_A');%transmission rate(Mean and confidence interval)
[fy_beta1_B,fx_beta1_B,Mean_beta1_B]= modelCI(time,New_beta_B');%transmission rate(Mean and confidence interval)

%% 计算MAE
MAE_Mean_A=sum(abs(Mean1_A-Flu_cases_A'))/length(Flu_cases_A)
MAE_Mean_B=sum(abs(Mean1_B-Flu_cases_B'))/length(Flu_cases_B)

%% 计算(from week 40 of the previous year to week 17 of the following year)的beta均值
BetaA_mean_15_16=mean(Mean_beta1_A(39:69))
BetaB_mean_15_16=mean(Mean_beta1_B(39:69))

BetaA_mean_16_17=mean(Mean_beta1_A(92:121))
BetaB_mean_16_17=mean(Mean_beta1_B(92:121))

BetaA_mean_17_18=mean(Mean_beta1_A(144:173))
BetaB_mean_17_18=mean(Mean_beta1_B(144:173))

BetaA_mean_18_19=mean(Mean_beta1_A(196:225))
BetaB_mean_18_19=mean(Mean_beta1_B(196:225))

save data;

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(2,2,[.14 .14],[.1 .04],[.08 .01]);
left_color = [1 0 0];
right_color = [0 0 1];
set(fig,'defaultAxesColorOrder',[left_color; right_color]);
axes(ha(1));
yyaxis left;
H_F1=fill(fx2_A,sqrt(fy2_A),[1 0.6 0.8]);
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time,sqrt(Mean2_A),'r-','LineWidth',1.2)
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','Color',[1 0 0],'fontsize',18)
set(gca,'xtick',[1:15:259]);
set(gca,'xticklabel',{BB{2:15:260,3}});
%axis([0 181 0 350]);
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
xlim([0.5 length(time)+0.5])
ax = gca;
ax.YColor = 'r';
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
yyaxis right;
H_F2=fill(fx_beta1_A,fy_beta1_A,[0.57 0.82 0.99]);
set(H_F2,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),Mean_beta1_A,'b','LineWidth',1.2)
ylabel('Transmission rate ($\beta_{1}(t)$)','Color',[0 0 1],'Interpreter','latex','fontsize',18)
xlim([0.5 length(time)+0.5])
ylim([0 4])
ax = gca;
ax.YColor = 'b';
h=legend('95% CI','New cases','95% CI','Transmission rate');
set(h,'box','off');
title('(A) Influenza A')
set(gca,'FontSize',15)
alpha(0.5);

axes(ha(2));
plot(time,sqrt(Flu_cases_A),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
H_F3=fill(fx1_A,sqrt(fy1_A),[1 0.075 0.65]);
set(H_F3,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),sqrt(Mean1_A),'Color',[1 0.075 0.65],'LineWidth',1.2)
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','fontsize',18)
xlim([0.5 length(time)+0.5])
set(gca,'xtick',[1:15:259]);
set(gca,'xticklabel',{BB{2:15:260,3}});
%axis([0 181 0 350]);
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
xlim([0.5 length(time)+0.5])
h=legend('Actual new cases','95% CI','Estimated new cases');
set(h,'box','off');
alpha(0.3);
set(gca,'FontSize',15)
title('(B) Influenza A')



left_color = [1 0 0];
right_color = [0 0 1];
set(fig,'defaultAxesColorOrder',[left_color; right_color]);
axes(ha(3));
yyaxis left;
H_F1=fill(fx2_B,sqrt(fy2_B),[1 0.6 0.8]);
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time,sqrt(Mean2_B),'r-','LineWidth',1.2)
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','Color',[1 0 0],'fontsize',18)
set(gca,'xtick',[1:15:259]);
set(gca,'xticklabel',{BB{2:15:260,3}});
%axis([0 181 0 350]);
ylim([0 60])
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
xlim([0.5 length(time)+0.5])
ax = gca;
ax.YColor = 'r';
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
yyaxis right;
H_F2=fill(fx_beta1_B,fy_beta1_B,[0.57 0.82 0.99]);
set(H_F2,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),Mean_beta1_B,'b','LineWidth',1.2)
ylabel('Transmission rate ($\beta_{2}(t)$)','Color',[0 0 1],'Interpreter','latex','fontsize',18)
xlim([0.5 length(time)+0.5])
ylim([0 8])
ax = gca;
ax.YColor = 'b';
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
h=legend('95% CI','New cases','95% CI','Transmission rate');
set(h,'box','off');
title('(C) Influenza B')
set(gca,'FontSize',15)
alpha(0.5);

axes(ha(4));
plot(time,sqrt(Flu_cases_B),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
H_F3=fill(fx1_B,sqrt(fy1_B),[1 0.075 0.65]);
set(H_F3,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),sqrt(Mean1_B),'Color',[1 0.075 0.65],'LineWidth',1.2)
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','fontsize',18)
xlim([0.5 length(time)+0.5])
set(gca,'xtick',[1:15:259]);
set(gca,'xticklabel',{BB{2:15:260,3}});
%axis([0 181 0 350]);
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
xlim([0.5 length(time)+0.5])
h=legend('Actual new cases','95% CI','Estimated new cases');
set(h,'box','off');
alpha(0.3);
set(gca,'FontSize',15)
title('(D) Influenza B')


%print(['fig5','.eps'],'-depsc','-r600');

