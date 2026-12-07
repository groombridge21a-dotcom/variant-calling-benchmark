REF = "ref/chr20.fa"
DEPTHS = ["4x", "9x", "18x"]
SIM_N = {"9x": 2000000, "18x": 4000000}

rule all:
    input:
        expand("results_summary_{d}.txt", d=DEPTHS)

rule simulate:
    wildcard_constraints:
        d = "9x|18x"
    input:
        REF
    output:
        r1 = "data/sim{d}_1.fq",
        r2 = "data/sim{d}_2.fq",
        truth = "data/sim{d}-truth.txt"
    params:
        n = lambda wc: SIM_N[wc.d]
    shell:
        "wgsim -N {params.n} -1 150 -2 150 -r 0.001 -R 0.0001 -S 42 {input} {output.r1} {output.r2} > {output.truth}"

rule align:
    wildcard_constraints:
        d = "9x|18x"
    input:
        ref = REF,
        r1 = "data/sim{d}_1.fq",
        r2 = "data/sim{d}_2.fq"
    output:
        "data/sm_sim{d}.sorted.bam"
    threads: 4
    shell:
        "bwa mem -t {threads} {input.ref} {input.r1} {input.r2} | samtools sort -@ 2 -o {output}"

rule subsample_4x:
    input:
        "data/sm_sim9x.sorted.bam"
    output:
        "data/sm_sim4x.sorted.bam"
    shell:
        "samtools view -b -s 42.5 {input} -o {output}"

rule call:
    input:
        ref = REF,
        bam = "data/sm_sim{d}.sorted.bam"
    output:
        "data/sm_sim{d}.vcf"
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

rule truth_sort:
    input:
        "data/sm_truth9x.vcf"
    output:
        vcf = "data/sm_truth9x.sorted.vcf.gz",
        idx = "data/sm_truth9x.sorted.vcf.gz.csi"
    shell:
        """
        bcftools sort {input} -Oz -o {output.vcf}
        bcftools index -f {output.vcf}
        """

rule benchmark:
    input:
        truth = "data/sm_truth9x.sorted.vcf.gz",
        calls = "data/sm_sim{d}.vcf"
    output:
        "results_summary_{d}.txt"
    shell:
        r"""
        bcftools view -v snps {input.calls} -Oz -o data/sm_calls{wildcards.d}.snps.vcf.gz
        bcftools index -f data/sm_calls{wildcards.d}.snps.vcf.gz
        rm -rf data/sm_isec{wildcards.d}
        bcftools isec -p data/sm_isec{wildcards.d} {input.truth} data/sm_calls{wildcards.d}.snps.vcf.gz
        python benchmark.py data/sm_isec{wildcards.d}/0002.vcf data/sm_isec{wildcards.d}/0001.vcf data/sm_isec{wildcards.d}/0000.vcf > {output}
        """
