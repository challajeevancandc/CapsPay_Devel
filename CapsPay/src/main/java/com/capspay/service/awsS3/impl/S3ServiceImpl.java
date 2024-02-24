package com.capspay.service.awsS3.impl;

import com.amazonaws.HttpMethod;
import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.*;
import com.amazonaws.services.s3.model.lifecycle.LifecycleFilter;
import com.amazonaws.services.s3.model.lifecycle.LifecyclePrefixPredicate;
import com.capspay.dao.common.CommonDao;
import com.capspay.service.awsS3.S3Service;
import org.apache.commons.io.IOUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import java.io.InputStream;
import java.net.URL;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

@Service(value = "S3Service")
@PropertySource("file:///var/capspay/login.properties")
public class S3ServiceImpl implements S3Service {

    private static final Logger logger = LoggerFactory.getLogger(S3ServiceImpl.class);

    @Autowired
    Environment environment;
    @Autowired
    CommonDao commonDao;

    public ResponseEntity<Map<String, String>> sendtoS3(String sourcePath, String fileName, String targetFileName, String targetPath) throws Exception {
        Map<String, String> s3ResponseMap = null;
        AmazonS3 amazonS3Client = null;
        try {
            logger.info("sendtoS3 - Started");

            String bucketName = environment.getProperty("S3_BUCKET_NAME");
            s3ResponseMap = new HashMap<>();
            if (sourcePath != null && !sourcePath.isEmpty()) {
                targetPath = Paths.get(targetPath, (targetFileName != null && !targetFileName.isEmpty()) ? targetFileName : fileName).toString();
                Path sourceFilePath = Paths.get(sourcePath);
                logger.info("targetPath: " + targetPath);
                amazonS3Client = AmazonS3ClientBuilder.standard()
                        .withRegion(environment.getProperty("AWS_REGION"))
                        .withCredentials(new DefaultAWSCredentialsProviderChain())
                        .build();
                // Upload the file to S3
                PutObjectRequest request = new PutObjectRequest(bucketName, targetPath, sourceFilePath.toFile());
                PutObjectResult result = amazonS3Client.putObject(request);

//                BucketLifecycleConfiguration.Rule expirationRule = new BucketLifecycleConfiguration.Rule()
//                        .withId("ExpireRule_"+targetPath)
//                        .withFilter(new LifecycleFilter(new LifecyclePrefixPredicate(targetPath)))
//                        .withStatus(BucketLifecycleConfiguration.ENABLED)
//                        .withExpirationInDays(1);

                BucketLifecycleConfiguration.Rule expirationRule = new BucketLifecycleConfiguration.Rule();
                expirationRule.setId("ExpireRule_" + targetPath);
                expirationRule.setFilter(new LifecycleFilter(new LifecyclePrefixPredicate(targetPath)));
                expirationRule.setStatus(BucketLifecycleConfiguration.ENABLED);
                expirationRule.setExpirationInDays(1);

                BucketLifecycleConfiguration configuration = new BucketLifecycleConfiguration().withRules(expirationRule);
                SetBucketLifecycleConfigurationRequest bucketLifeCyclerequest = new SetBucketLifecycleConfigurationRequest(bucketName, configuration);
                amazonS3Client.setBucketLifecycleConfiguration(bucketLifeCyclerequest);

                int expirationTimeInMinutes = 10;
                Date expiration = new Date();
                long expTimeMillis = expiration.getTime();
                expTimeMillis += expirationTimeInMinutes * 60 * 1000; // Set expiration time in milliseconds
                expiration.setTime(expTimeMillis);

                // Generate the pre-signed URL
                GeneratePresignedUrlRequest generatePresignedUrlRequest =
                        new GeneratePresignedUrlRequest(bucketName, targetPath)
                                .withMethod(HttpMethod.GET)
                                .withExpiration(expiration);

               URL presignedURL = amazonS3Client.generatePresignedUrl(generatePresignedUrlRequest);

                s3ResponseMap.put("fileKey", request.getKey());
                s3ResponseMap.put("versionId", result.getVersionId());
                s3ResponseMap.put("preSignedURL",presignedURL.toString());
                s3ResponseMap.put("expTimeSeconds",String.valueOf(expTimeMillis/1000));
                s3ResponseMap.put("errorMessage", "");

                Files.delete(sourceFilePath);
            }

        } catch (AmazonS3Exception s3Exception) {
            logger.error("S3 Exception in Class : " + s3Exception.getStackTrace()[1].getClassName() + " and Method : " + s3Exception.getStackTrace()[1].getMethodName() + " : " + s3Exception.getMessage());
            commonDao.saveAPILog(s3Exception.getStackTrace()[1].getMethodName(), "S3 Exception", "Exception Message : " + s3Exception.getStackTrace()[1].getClassName() + ":" + s3Exception.getMessage(), "");
            s3ResponseMap.put("errorMessage", "Error uploading file: " + s3Exception.getMessage());
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "S3ServiceImpl", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
            s3ResponseMap.put("errorMessage", "Error uploading file: " + e.getMessage());
        }finally {
            // Close S3 client
            if (amazonS3Client != null) {
                amazonS3Client.shutdown();
            }
            s3ResponseMap = null;
        }
        return ResponseEntity.ok(s3ResponseMap);
    }

    public ResponseEntity<byte[]> getFromS3(String fileKey, String versionId) throws Exception {

        HttpHeaders headers = null;
        byte[] bytes = null;
        try {
            logger.info("getFromS3 - Started");

            String bucketName = environment.getProperty("S3_BUCKET_NAME");
            if (fileKey != null && !fileKey.isEmpty()) {
                AmazonS3 amazonS3Client = AmazonS3ClientBuilder.standard()
                        .withRegion(environment.getProperty("AWS_REGION"))
                        .withCredentials(new DefaultAWSCredentialsProviderChain())
                        .build();

                // Download the file from S3
                GetObjectRequest downloadRequest = null;
                if(versionId == null || versionId.isEmpty()){
                     downloadRequest = new GetObjectRequest(bucketName, fileKey);
                }else{
                     downloadRequest = new GetObjectRequest(bucketName, fileKey,versionId);
                }

                S3Object downloadObject = amazonS3Client.getObject(downloadRequest);

                InputStream objectData = downloadObject.getObjectContent();
                bytes = IOUtils.toByteArray(objectData);

                headers = new HttpHeaders();
                headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
                headers.setContentDispositionFormData("attachment", fileKey);
            }
        } catch (AmazonS3Exception s3Exception) {
            logger.error("S3 Exception in Class : " + s3Exception.getStackTrace()[1].getClassName() + " and Method : " + s3Exception.getStackTrace()[1].getMethodName() + " : " + s3Exception.getMessage());
            commonDao.saveAPILog(s3Exception.getStackTrace()[1].getMethodName(), "S3 Exception", "Exception Message : " + s3Exception.getStackTrace()[1].getClassName() + ":" + s3Exception.getMessage(), "");
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "S3ServiceImpl", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
        }
        return ResponseEntity.ok()
                .headers(headers)
                .body(bytes);
    }


}
