function error = fitness_fun(x,input_number,hide_number,output_number,net,input_data,output_data)
%每一个个体都有独立的权值与偏置值组成的编码信息，errer评估当前个体x的适应度
%x                 个体
%input_number      输入层节点个数
%hide_number       隐层节点个数
%output_number     输出层节点个数
%net               
%input_data        数据输入
%output_data       数据输出
 
%从个体编码信息中得出权值与偏置值
w1 = x(1,1:input_number*hide_number);
b1 = x(1,input_number*hide_number+1:input_number*hide_number+hide_number);
w2 = x(1,input_number*hide_number+hide_number+1:input_number*hide_number+hide_number+hide_number*output_number);
b2 = x(1,input_number*hide_number+hide_number+hide_number*output_number+1:input_number*hide_number+hide_number+hide_number*output_number+output_number);
 
net.iw{1,1} = reshape(w1,hide_number,input_number);
net.lw{2,1} = reshape(w2,output_number,hide_number);
net.b{1} = reshape(b1,hide_number,1);
net.b{2} = reshape(b2,output_number,1);
 
%设置神经网络参数
net.trainparam.epochs = 500;
net.trainparam.lr = 0.1;%learn rate
net.trainparam.goal = 0.0000001;
net.trainparam.show = 10;%
net.trainparam.showWindow = 1;%
net.trainParam.max_fail=20;                 % 最小确认失败次数
 
%训练神经网络
net = train(net,input_data,output_data);
 
%得出预测值
p_out = sim(net,input_data);
 
%计算误差作为当前个体的适应度
error = sum(abs(output_data-p_out));
end
