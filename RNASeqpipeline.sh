#!/bin/bash

SECONDS=0

#Change working directory 
#cd /RNA_seq_pipeline/

#Step 1: Run fastqc
fastqc data/demo.fastq -0 data/

# run trimmomatic to trim reads with poor quality
java -jar /usr/share/java/trimmomatic-0.39.jar SE -threads 4 data/demo.fastq data/demo_trimmed.fastq TRAILING:10 -phred33
echo "Trimmomatic finished running!"

#post_trim_QC
fastqc data/demo_trimmed.fastq -o data/ 
echo "post trim QC finished running"

# STEP 2: Run HISAT2
# mkdir HISAT2
# get the genome indices
# wget https://genome-idx.s3.amazonaws.com/hisat/grch38_genome.tar.gz
#cd ..

# run alignment
hisat2 -q --rna-strandness R -x HISAT2/genome-idx.s3.amazonaws.com/hisat/grch38_genome/grch38/genome -U data/demo_trimmed.fastq | samtools sort -o HISAT2/demo_trimmed.bam
echo "HISAT2 finished running!"

# STEP 3: Run featureCounts - Quantification
# cd quants
# get gtf
# wget http://ftp.ensembl.org/pub/release-106/gtf/homo_sapiens/Homo_sapiens.GRCh38.106.gtf.gz
#cd ..

featureCounts -S 2 -a quants/Homo_sapiens.GRCh38.106.gtf -o quants/demo_featurecounts.txt HISAT2/demo_trimmed.bam
echo "featureCounts finished running!"


duration=$SECONDS
echo "$(($duration / 60)) minutes and $(($duration % 60)) seconds elapsed."
