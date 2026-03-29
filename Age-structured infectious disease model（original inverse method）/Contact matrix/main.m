clc
clear
A_day=xlsread('contact_matrices.xlsx');
Sex_Loc=xlsread('Population by region, age, and sex.xlsx');
D=A_day;

for i=1:21
    Sex_Loc_FM(1,i)=Sex_Loc(1,(i-1)*3+4);
end
Sex_Loc16=[Sex_Loc_FM(1:15),sum(Sex_Loc_FM(16:end))];

for j=1:16
    Y(j,:)=D(j,:)*Sex_Loc16(j);
end

for i=1:16
    for j=1:16
        if i~=j
            E(i,j)=(Y(i,j)+Y(j,i))/2;
        else
            E(i,j)=Y(i,j);
        end
    end
end

for j=1:16
    EE(j,:)=E(j,:)/Sex_Loc16(j);
end

A_month=EE*30;
[m,n]=meshgrid(1:16);
EE=EE(end:-1:1,:);
A_Month=A_month(end:-1:1,:);

figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(1,1,[.1 .09],[.15 .055],[.08 .02]);
% axes(ha(1));
% imagesc(EE)
% set(gca,'xtick',[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16]);
% set(gca,'xticklabel',{'0-4','5-9','10-14','15-19','20-24','25-29','30-34','35-39','40-44','45-49','50-54','55-59','60-64','65-69','70-74','75+'});
% set(gca,'ytick',[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16]);
% set(gca,'yticklabel',{'75+','70-74','65-69','60-64','55-59','50-54','45-49','40-44','35-39','30-34','25-29','20-24','15-19','10-14','5-9','0-4'});
% ylabel('Age of contacts','FontSize',18)
% xlabel('Age of participants','FontSize',18)
% colormap parula;
% %set(gca,'FontSize',10)
% title('(A)','FontSize',18)
% text(m(:),n(:),cellfun(@(x)[num2str(x,'%.2f\n')],num2cell(EE(:)),'UniformOutput',false),'HorizontalAlignment','center','color','k','FontSize',8)
% xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
% xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
% yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
% xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
% ytextp=5.53*yt(3)*ones(1,length(xt));
% text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',10);
% set(gca,'xticklabel','');% 将原有的标签隐去


axes(ha(1));
bar3(EE)
imagesc(A_Month)
set(gca,'xtick',[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16]);
set(gca,'xticklabel',{'0-4','5-9','10-14','15-19','20-24','25-29','30-34','35-39','40-44','45-49','50-54','55-59','60-64','65-69','70-74','75+'});
set(gca,'ytick',[1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16]);
set(gca,'yticklabel',{'75+','70-74','65-69','60-64','55-59','50-54','45-49','40-44','35-39','30-34','25-29','20-24','15-19','10-14','5-9','0-4'});
ylabel('Age of contacts','FontSize',18)
xlabel('Age of participants','FontSize',18)
colormap(slanCM('rainbow'))
%colormap(slanCM('terrain'))
colormap(slanCM('twilight'))
%title('(B)','FontSize',18)
text(m(:),n(:),cellfun(@(x)[num2str(x,'%.1f\n')],num2cell(A_Month(:)),'UniformOutput',false),'HorizontalAlignment','center','color','w','FontSize',8)
%set(gca,'FontSize',10)
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=5.53*yt(3)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',10);
set(gca,'xticklabel','');% 将原有的标签隐去

%print(['fig8','.eps'],'-depsc','-r600');