clc;
clear all;
close all;
%%
%导入数据
% 
% data  = load('data.mat');
% input_data = (data.input)';
% output_data = data.output;
T=[];P=[];C=[];
G=[40 50 70 90 120 140 170 190 220 250 270 290 300 100 150 200 240];
gx=xlsread('1_8TSA.xlsx','Sheet8'); 
for I=1:17
    t=gx(:,I);
    T=[T;t];
    for j=1:99
        g=G(I);
        P=[P;[52*pi/99*j g]];
    end
end
input_data=P';
output_data=T';
 
%训练使用数据
input_data_tr = input_data(:,1:1287);
output_data_tr  = output_data(:,1:1287);
 
%测试使用数据
input_data_te = input_data(:,1288:1683);
output_data_te = output_data(:,1288:1683);
 
%训练数据归一�?
[input_tr,p] = mapminmax(input_data_tr);
[output_tr,q] = mapminmax(output_data_tr);
%%
%生成网络
input_number = 2;
hide_number = 20;
output_number = 1;
net = newff(input_tr,output_tr,hide_number);
%%
%遗传算法
%定义参数
size = 10;%种群规模 10
time = 50;%迭代次数
pcross = 0.4;%交叉概率
pvariation = 0.2;%变异概率
l = hide_number*input_number+output_number*hide_number+hide_number+output_number;%编码长度
 
%定义种群结构�?
individuals = struct('fitness',zeros(1,size),'chorm',[]);%chorm编码信息 fitness适应�?
 
%初始化种�?
lenchrom = ones(1,l);
bound = [-3*ones(l,1) 3*ones(l,1)];
for i = 1:size
    individuals.chorm(i,:) = Code(lenchrom,bound);
    x = individuals.chorm(i,:);
    individuals.fitness(1,i) = fitness_fun(x,input_number,hide_number,output_number,net,input_tr,output_tr);
end
best_fitness = 10;%�?��个体适应�?
best_chorm = zeros(1,l);%�?��个体染色体编�?
trace = zeros(1,time);
b = [];
%进化
for i = 1:time
    i
    %择优
    individuals = Select(individuals,size);
    %交叉
    individuals = Cross(size,individuals,pcross,l);
    %变异
    individuals = Variation(size,pvariation,l,i,time,individuals,3,-3);
    %进化之后的�?应度
    for j = 1:size
        x = individuals.chorm(j,:);
        individuals.fitness(1,j) = fitness_fun(x,input_number,hide_number,output_number,net,input_tr,output_tr);
    end
    %�?��个体
    [new_best_fitness,index] = min(individuals.fitness);
    new_best_chorm = individuals.chorm(index,:);
    %�?��个体
    [worst_fitness,index] = max(individuals.fitness);
    if new_best_fitness<best_fitness
       best_fitness = new_best_fitness;
       best_chorm = new_best_chorm;
    end
    b = [b best_fitness];
    %淘汰�?��个体
    individuals.fitness(1,index) = best_fitness;
    individuals.chorm(index,:) = best_chorm;
    %平均适应�?
    trace(1,i) = sum(individuals.fitness)/size;
end
%%
%测试
%生成神经网络权�?与偏置�?
x = best_chorm;
w1 = x(1,1:input_number*hide_number);
b1 = x(1,input_number*hide_number+1:input_number*hide_number+hide_number);
w2 = x(1,input_number*hide_number+hide_number+1:input_number*hide_number+hide_number+hide_number*output_number);
b2 = x(1,input_number*hide_number+hide_number+hide_number*output_number+1:input_number*hide_number+hide_number+hide_number*output_number+output_number);
%生成神经网络
net.iw{1,1} = reshape(w1,hide_number,input_number);
net.lw{2,1} = reshape(w2,output_number,hide_number);
net.b{1} = reshape(b1,hide_number,1);
net.b{2} = reshape(b2,output_number,1);
%设置神经网络参数
net.trainparam.epochs = 5000;
net.trainparam.lr = 0.1;%learn rate
net.trainparam.goal = 0.0000001;
net.trainParam.max_fail=20;                 % �?��确认失败次数
%训练神经网络
net = train(net,input_tr,output_tr);
%归一化输入测试数�?
input_te = mapminmax('apply',input_data_te,p);
%输入神经网络
o = sim(net,input_te);
output = mapminmax('reverse',o,q);
Error = abs(output_data_te-output);
Errorrate = 100.*Error./output_data_te;
Errorrate = reshape(Errorrate,99,4);
S = sum(Errorrate,'all')/396;
%计算理论模型
XX=66;
d=15;
r=0.25;
phi=[];dL=[];
for i=0:1:49
    phi(i+1)=i*pi/2;
    dL(i+1)=sqrt(XX^2+(d+1+phi(i+1)*(r+1))^2)-sqrt(XX^2+d^2)+65;
end
b=fliplr(dL);
b(1)=[];
dL=[dL b];
M=[dL dL dL dL];
error=abs(M-output_data_te);
% 画图
figure;
hold on;%BP网络误差
subplot(2,1,1)
hold on;
plot(output_data_te,'--k','linewidth',1);
plot(M,':r','linewidth',1)
plot(output,'-b','linewidth',1)
ylabel('Position(mm)','fontsize',14,'fontname','times new roman');
z1=legend('Experimental result','TSA model','BP network');
set(z1 ,'box','off','fontsize',12,'fontname','times new roman'); %去除图例边框
subplot(2,1,2)
hold on;
plot(error,'-.r','linewidth',1.5);
plot(Error,'-b','linewidth',1.5);
xlabel('Time(s)','fontsize',14,'fontname','times new roman');
ylabel('Error(mm)','fontsize',14,'fontname','times new roman');
z2=legend('TSA model error','BP network error');
set(z2 ,'box','off','fontsize',12,'fontname','times new roman'); %去除图例边框
figure;
hold on;%BP网络百分比误�?
plot(Errorrate(:,1),'-m','linewidth',1.5);
plot(Errorrate(:,2),'--g','linewidth',1.5);
plot(Errorrate(:,3),':b','linewidth',1.5);
plot(Errorrate(:,4),'-.r','linewidth',1.5);
xlabel('Time(s)','fontsize',16,'fontname','times new roman');
ylabel('Error rate(%)','fontsize',16,'fontname','times new roman');
z3=legend('100g','150g','200g','250g');
set(z3 ,'box','off','fontsize',16,'fontname','times new roman'); %去除图例边框