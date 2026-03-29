clc
clear
%% 实际数据 （以西藏为例）
[AA,BB]=xlsread('weather_2004-2018newpopu.csv');
%% 找到第16列包含'Tibet'的行号
row_indices = find(cellfun(@(x) contains(x, 'Tibet', 'IgnoreCase', true), BB(:,16)));
SF_cases=AA(row_indices-1,17);
%% 用泊松分布生成NN组新的数据
NN=1000;
for i=1:length(SF_cases)
    New_Cases(:,i)=random('Poisson',SF_cases(i),1,NN);
end

n=length(SF_cases);
time=[1:1:n];%月数
dt=0.001;
t=1:dt:n;

for j=1:NN
    [beta,new_cases_P] = Beta_Inverse(time,dt,New_Cases(j,:),n);
    New_beta(j,:)=beta;
    Cases_P(j,:)=new_cases_P;
end

[fy1,fx1,Mean1]= modelCI(time,Cases_P');%new cases(Mean and confidence interval)
[fy2,fx2,Mean2]= modelCI(time,New_Cases');%new cases(Mean and confidence interval)
[fy_beta1,fx_beta1,Mean_beta1]= modelCI(time,New_beta');%transmission rate(Mean and confidence interval)

save data_Tibet;

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(1,2,[.09 .13],[.09 .05],[.06 .01]);
left_color = [1 0 0];
right_color = [0 0 1];
set(fig,'defaultAxesColorOrder',[left_color; right_color]);
axes(ha(1));
yyaxis left;
H_F1=fill(fx2,fy2,[1 0.6 0.8]);
set(H_F1,{'LineStyle'},{'none'});
hold on
plot(time,Mean2,'r-','LineWidth',1.2)
ylabel('New cases','Color',[1 0 0])
set(gca,'xtick',[1 13 25 37 49 61 73 85 97 109 121 133 145 157 169 181]);
set(gca,'xticklabel',{'2004','2005','2006','2007','2008','2009','2010','2011','2012','2013','2014','2015','2016','2017','2018','2019'});
%axis([0 181 0 350]);
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
xlim([0.5 length(time)+0.5])
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
ax.YColor = 'r';
yyaxis right;
H_F2=fill(fx_beta1,fy_beta1,[0.57 0.82 0.99]);
set(H_F2,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),Mean_beta1,'b','LineWidth',1.2)
ylabel('Transmission rate (\beta(t))','Color',[0 0 1])
xlim([0.5 length(time)+0.5])
ax = gca;
ax.YColor = 'b';
legend('95% CI','New cases','95% CI','Transmission rate')
title('(A)')
set(gca,'FontSize',15)
alpha(0.5);

axes(ha(2));
plot(time,SF_cases,'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
H_F3=fill(fx1,fy1,[1 0.075 0.65]);
set(H_F3,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),Mean1,'Color',[1 0.075 0.65],'LineWidth',1.2)
ylabel('New cases')
xlim([0.5 length(time)+0.5])
set(gca,'xtick',[1 13 25 37 49 61 73 85 97 109 121 133 145 157 169 181]);
set(gca,'xticklabel',{'2004','2005','2006','2007','2008','2009','2010','2011','2012','2013','2014','2015','2016','2017','2018','2019'});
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
legend('Actual new cases','95% CI','Estimated new cases')
alpha(0.3);
set(gca,'FontSize',15)
title('(B)')

%print(['fig_Re','.eps'],'-depsc','-r300');

