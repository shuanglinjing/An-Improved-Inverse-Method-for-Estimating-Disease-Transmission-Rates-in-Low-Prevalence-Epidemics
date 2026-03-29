function [fy,fx,Mean]= modelCI(day,X)


for i=1:length(day)
    b=mean(X(i,:));  % mean
    b_ci=[quantile(X(i,:),0.025); quantile(X(i,:),0.975)]; % 95%CI
    Mean(i)=b;
    meanci(:,i)=b_ci;
end
f=zeros(length(Mean),2);
i=1;
for t = 1:1:length(day)
    f(i,1)=max([meanci(1,i),meanci(2,i)]); 
    f(i,2)=min([meanci(1,i),meanci(2,i)]);
    i=i+1;
end
t = 1:1:length(day);
fy=cat(2,f(:,1)',flipdim(f(:,2),1)')';
fx=cat(2,t,flipdim(t',1)')';