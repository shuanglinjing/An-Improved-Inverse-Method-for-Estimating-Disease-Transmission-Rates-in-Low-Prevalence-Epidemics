clc
clear
%% 实际数据
load('Flu_data_age.mat','Flu_data_age')

%% 用泊松分布生成NN组新的数据
NN=1000;
for i=1:size(Flu_data_age,2)
    for j=1:size(Flu_data_age,1)
        New_Cases_Age(:,j,i)=random('Poisson',Flu_data_age(j,i),1,NN);
    end
end

n=size(Flu_data_age,2);
time=[1:1:n];%月数
dt=0.001;
t=1:dt:n;

for i=1:NN
    [beta_age,new_cases_age] = Beta_Inverse(time,dt,New_Cases_Age(i,:,:),n);
    New_beta_Age(i,:,:)=beta_age;
    Cases_P_Age(i,:,:)=new_cases_age;
end

for j=1:size(Flu_data_age,1)
    [fy1(j,:),fx1(j,:),Mean1(j,:)]= modelCI(time,squeeze(New_Cases_Age(:,j,:))');%new cases(Mean and confidence interval)
    [fy2(j,:),fx2(j,:),Mean2(j,:)]= modelCI(time,squeeze(Cases_P_Age(:,j,:))');%new cases(Mean and confidence interval)
    [fy_beta(j,:),fx_beta(j,:),Mean_beta(j,:)]= modelCI(time,squeeze(New_beta_Age(:,j,:))');%transmission rate(Mean and confidence interval)
end

save data;

Label_title={'0-4 years old','5-9 years old','10-14 years old','15-19 years old','20-24 years old','25-29 years old','30-34 years old',...
    '35-39 years old','40-44 years old','45-49 years old','50-54 years old','55-59 years old','60-64 years old','65-69 years old','70-74 years old','75+ years old'};

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(4,4,[.14 .15],[.1 .04],[.09 .01]);
for j=1:size(Flu_data_age,1)
    left_color = [1 0 0];
    right_color = [0 0 1];
    set(fig,'defaultAxesColorOrder',[left_color; right_color]);
    axes(ha(j));
    yyaxis left;
    H_F1=fill(fx2(j,:),fy2(j,:),[1 0.6 0.8]);
    set(H_F1,{'LineStyle'},{'none'});
    hold on
    plot(time,Mean2(j,:),'r-','LineWidth',1.2)
    if j==5
       ylabel('New cases','Color',[1 0 0])
    end
    set(gca,'xtick',[1 13 25 37 49 61]);
    set(gca,'xticklabel',{'2015','2016','2017','2018','2019','2020'});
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
    yyaxis right;
    H_F2=fill(fx_beta(j,:),fy_beta(j,:),[0.57 0.82 0.99]);
    set(H_F2,{'LineStyle'},{'none'});
    hold on
    plot(t(1:1/dt:length(t)),Mean_beta(j,:),'b','LineWidth',1.2)
    if j==8
       ylabel('Transmission rate (\beta_{1}(t))','Color',[0 0 1])
    end
    xlim([0.5 length(time)+0.5])
    %ylim([0 4])
    ax = gca;
    ax.YColor = 'b';
    title(Label_title(j))
    set(gca,'FontSize',12)
    alpha(0.5);
end
h=legend('95% CI','New cases','95% CI','Transmission rate');
set(h,'box','off');

% axes(ha(2));
% plot(time,Flu_cases_A,'o','Color',[0.067 0.66 0.3],'LineWidth',1)
% hold on
% H_F3=fill(fx1_A,fy1_A,[1 0.075 0.65]);
% set(H_F3,{'LineStyle'},{'none'});
% hold on
% plot(t(1:1/dt:length(t)),Mean1_A,'Color',[1 0.075 0.65],'LineWidth',1.2)
% ylabel('New cases')
% xlim([0.5 length(time)+0.5])
% set(gca,'xtick',[1:15:259]);
% set(gca,'xticklabel',{BB{2:15:260,3}});
% %axis([0 181 0 350]);
% xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
% xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
% yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
% xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
% ytextp=-0.02*yt(2)*ones(1,length(xt));
% text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
% set(gca,'xticklabel','');% 将原有的标签隐去
% xlim([0.5 length(time)+0.5])
% h=legend('Actual new cases','95% CI','Estimated new cases');
% set(h,'box','off');
% alpha(0.3);
% set(gca,'FontSize',15)
% title('(B) Influenza A')
% 
% 
% 
% left_color = [1 0 0];
% right_color = [0 0 1];
% set(fig,'defaultAxesColorOrder',[left_color; right_color]);
% axes(ha(3));
% yyaxis left;
% H_F1=fill(fx2_B,fy2_B,[1 0.6 0.8]);
% set(H_F1,{'LineStyle'},{'none'});
% hold on
% plot(time,Mean2_B,'r-','LineWidth',1.2)
% ylabel('New cases','Color',[1 0 0])
% set(gca,'xtick',[1:15:259]);
% set(gca,'xticklabel',{BB{2:15:260,3}});
% %axis([0 181 0 350]);
% xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
% xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
% yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
% xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
% ytextp=-0.02*yt(2)*ones(1,length(xt));
% text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
% set(gca,'xticklabel','');% 将原有的标签隐去
% xlim([0.5 length(time)+0.5])
% ax = gca;
% ax.YColor = 'r';
% yyaxis right;
% H_F2=fill(fx_beta1_B,fy_beta1_B,[0.57 0.82 0.99]);
% set(H_F2,{'LineStyle'},{'none'});
% hold on
% plot(t(1:1/dt:length(t)),Mean_beta1_B,'b','LineWidth',1.2)
% ylabel('Transmission rate (\beta_{2}(t))','Color',[0 0 1])
% xlim([0.5 length(time)+0.5])
% ylim([0 4])
% ax = gca;
% ax.YColor = 'b';
% h=legend('95% CI','New cases','95% CI','Transmission rate');
% set(h,'box','off');
% title('(C) Influenza B')
% set(gca,'FontSize',15)
% alpha(0.5);
% 
% axes(ha(4));
% plot(time,Flu_cases_B,'o','Color',[0.067 0.66 0.3],'LineWidth',1)
% hold on
% H_F3=fill(fx1_B,fy1_B,[1 0.075 0.65]);
% set(H_F3,{'LineStyle'},{'none'});
% hold on
% plot(t(1:1/dt:length(t)),Mean1_B,'Color',[1 0.075 0.65],'LineWidth',1.2)
% ylabel('New cases')
% xlim([0.5 length(time)+0.5])
% set(gca,'xtick',[1:15:259]);
% set(gca,'xticklabel',{BB{2:15:260,3}});
% %axis([0 181 0 350]);
% xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
% xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
% yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
% xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
% ytextp=-0.02*yt(2)*ones(1,length(xt));
% text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
% set(gca,'xticklabel','');% 将原有的标签隐去
% xlim([0.5 length(time)+0.5])
% h=legend('Actual new cases','95% CI','Estimated new cases');
% set(h,'box','off');
% alpha(0.3);
% set(gca,'FontSize',15)
% title('(D) Influenza B')


%print(['fig4','.eps'],'-depsc','-r600');

