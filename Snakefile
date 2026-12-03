REF = "ref/chr20.fa"

rule simulate:
    input:
        REF
    output:
        r1 = "data/sim9x_1.fq",
        r2 = "data/sim9x_2.fq",
        truth = "data/sim9x-truth.txt"
    shell:
        "wgsim -N 2000000 -1 150 -2 150 -r 0.001 -R 0.0001 -S 42 {input} {output.r1} {output.r2} > {output.truth}"

rule all:
    input:
        "results_summary_9x.txt"

rule align:
    input:
        ref = REF,
        r1 = "data/sim9x_1.fq",
        r2 = "data/sim9x_2.fq"
    output:
        "data/sm_sim9x.sorted.bam"
    threads: 4
    shell:
        "bwa mem -t {threads} {input.ref} {input.r1} {input.r2} | samtools sort -@ 2 -o {output}"
rule call:
    input:
         ref = REF,
         bam = "data/sm_sim9x.sorted.bam"
    output:
        "data/sm_sim9x.vcf"
    shell:
        "bcftools mpileup -f {input.ref} {input.bam} | bcftools call -mv -Ov -o {output}"

rule truth:
    input:
        "data/sim9x-truth.txt"
    output:
        "data/sm_truth9x.vcf"
    shell:
        r"""
        printf '##fileformat=VCFv4.2\n##contig=<ID=chr20,length=64444167>\n#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\n' > {output}
        awk 'BEGIN{{OFS="\t"; m["M"]="AC"; m["R"]="AG"; m["W"]="AT"; m["S"]="CG"; m["Y"]="CT"; m["K"]="GT"}} length($3)==1 && length($4)==1 {{ alt=$4; if ($4 in m) {{ alt=m[$4]; gsub($3,"",alt) }} if (length(alt)==1) print $1,$2,".",$3,alt,".","PASS","." }}' {input} >> {output}
        """

rule benchmark:
    input:
        truth = "data/sm_truth9x.vcf",
        calls = "data/sm_sim9x.vcf"
    output:
        "results_summary_9x.txt"
    shell:
        r"""
        bgzip -c {input.truth} > data/sm_truth9x.vcf.gz
        bcftools sort data/sm_truth9x.vcf.gz -Oz -o data/sm_truth9x.sorted.vcf.gz
        bcftools index -f data/sm_truth9x.sorted.vcf.gz
        bcftools view -v snps {input.calls} -Oz -o data/sm_calls9x.snps.vcf.gz
        bcftools index -f data/sm_calls9x.snps.vcf.gz
        rm -rf data/sm_isec9x
        bcftools isec -p data/sm_isec9x data/sm_truth9x.sorted.vcf.gz data/sm_calls9x.snps.vcf.gz
        python benchmark.py data/sm_isec9x/0002.vcf data/sm_isec9x/0001.vcf data/sm_isec9x/0000.vcf > {output}
        """
