function ret = Cross(size,individuals,pcross,l)
%染色体交叉
for i = 1:size
    %随机产生要交叉的两个个体序号
    index = rand(1,2);
    while prod(index) == 0
       index = rand(1,2); 
    end
    index = ceil(index.*size);
    %是否交叉？
    p = rand;
    while p == 0
        p = rand;
    end
    if p>pcross
        %选择交叉位置
        position = rand;
        while position == 0
           position = rand; 
        end
        position = ceil(position*l);
        %交叉
        b = rand;%设置交叉权值
        a_adjust = individuals.chorm(index(1,1),position)*(1-b)+individuals.chorm(index(1,2),position)*b;
        b_adjust = individuals.chorm(index(1,1),position)*b+individuals.chorm(index(1,2),position)*(1-b);
        individuals.chorm(index(1,1),position) = a_adjust;
        individuals.chorm(index(1,2),position) = b_adjust;
    end
end
ret = individuals;
end
