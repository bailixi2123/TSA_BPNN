function ret = Select(individuals,size)
%轮盘赌法
%individuals        种群
%size               规模大小
 
%个体被选中的概率
k = 10;
f = k./individuals.fitness;%
p = f./sum(f);
%定义优选序列
select_index = zeros(1,size);
for i = 1:size
   p_rand = rand;%产生随机数
   while(p_rand == 0)
       p_rand = rand;
   end
   for j = 1:size
      p_rand = p_rand-p(1,j);
      if p_rand<0
          select_index(1,i) = j;%第j个被选中
          break;
      end
   end
end
individuals.chorm = individuals.chorm(select_index,:);%
individuals.fitness = individuals.fitness(1,select_index);
ret = individuals;
end
