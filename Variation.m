function ret = Variation(size,pvariation,l,g,time,individuals,max,min)
%染色体变异
for i = 1:size
    %选择变异的个体
    index = rand;
    while index == 0
       index = rand; 
    end
    index = ceil(index*size);
    %是否变异
    p = rand;
    while p==0
       p = rand; 
    end
    if p>pvariation
        %变异位置
        position = rand;
        while position == 0
           position = rand; 
        end
        position = ceil(position*l);
        fg = rand*((1-g/time)^2);
        pick = rand;
        if pick>0.5
            individuals.chorm(index,position) = individuals.chorm(index,position)+(individuals.chorm(index,position)-max)*fg;
        else
            individuals.chorm(index,position) = individuals.chorm(index,position)+(min-individuals.chorm(index,position))*fg;
        end
    end
end
ret = individuals;
end
