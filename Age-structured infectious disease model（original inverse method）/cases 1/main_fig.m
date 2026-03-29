clc
clear
load data.mat

for j=1:16
    MAE_cases(j)=sum(abs(Flu_data_age(j,:)-Mean2(j,:)))/length(Mean2(j,:));
end



Label_title={'0-4 years old','5-9 years old','10-14 years old','15-19 years old','20-24 years old','25-29 years old','30-34 years old',...
    '35-39 years old','40-44 years old','45-49 years old','50-54 years old','55-59 years old','60-64 years old','65-69 years old','70-74 years old','75+ years old'};

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(4,4,[.1 .06],[.09 .04],[.06 .08]);
for j=1:size(Flu_data_age,1)
    left_color = [1 0 0];
    right_color = [0 0 1];
    set(fig,'defaultAxesColorOrder',[left_color; right_color]);
    axes(ha(j));
    yyaxis left;
    H_F1=fill(fx1(j,:),sqrt(fy1(j,:)),[1 0.6 0.8]);
    set(H_F1,{'LineStyle'},{'none'});
    hold on
    plot(time,sqrt(Mean1(j,:)),'r-','LineWidth',1.2)
    if j==5
       ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','Color',[1 0 0],'Fontsize',30)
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
    ax.YAxis(1).Exponent = 2;         % 强制指数为4，显示“×10⁴”
    yyaxis right;
    H_F2=fill(fx_beta(j,:),fy_beta(j,:),[0.57 0.82 0.99]);
    set(H_F2,{'LineStyle'},{'none'});
    hold on
    plot(t(1:1/dt:length(t)),Mean_beta(j,:),'b','LineWidth',1.2)
    if j==8
       ylabel('Transmissibility ($\beta_{k}(t)$)','Interpreter','latex','Color',[0 0 1],'Fontsize',30)
    end
    xlim([0.5 length(time)+0.5])
    %ylim([0 4])
    ax = gca;
    ax.YColor = 'b';
    ax.YAxis(2).Exponent = -2;         % 强制指数为4，显示“×10⁴”
    % 设置坐标轴边框
    ax.Box = 'on';
    ax.LineWidth = 2;              % 较粗的边框
    title(Label_title(j))
    set(gca,'FontSize',12)
    alpha(0.5);
end
h=legend('95% CI','New cases','95% CI','Transmissibility');
set(h,'box','off');

fig = figure(2);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(4,4,[.1 .03],[.09 .04],[.06 .01]);
for j=1:size(Flu_data_age,1)
    axes(ha(j));
    plot(time,sqrt(Flu_data_age(j,:)),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
    hold on
    H_F3=fill(fx2(j,:),sqrt(fy2(j,:)),[1 0.075 0.65]);
    set(H_F3,{'LineStyle'},{'none'});
    hold on
    plot(t(1:1/dt:length(t)),sqrt(Mean2(j,:)),'Color',[1 0.075 0.65],'LineWidth',1.2)
    if j==5
       ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','FontSize',30)
    end
    xlim([0.5 length(time)+0.5])
    ax = gca;
    ax.YAxis(1).Exponent = 2;         % 强制指数为4，显示“×10⁴”
    % 设置坐标轴边框
    ax.Box = 'on';
    ax.LineWidth = 2;              % 较粗的边框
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
    alpha(0.3);
    set(gca,'FontSize',12)
    title(Label_title(j))
end
h=legend('Actual new cases','95% CI','Estimated new cases');
set(h,'box','off');

%print(['fig8SI','.eps'],'-depsc','-r600');

