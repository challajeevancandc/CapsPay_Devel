package com.capspay.utils;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import com.jcraft.jsch.Channel;
import com.jcraft.jsch.ChannelSftp;
import com.jcraft.jsch.JSch;
import com.jcraft.jsch.JSchException;
import com.jcraft.jsch.Session;
import com.jcraft.jsch.SftpException;

@Service ("sftpService")
public class SftpService {
	private static final Logger logger = LoggerFactory.getLogger(SftpService.class);
	
	public void sendFile(String sftpUser, String sftpPass, String sftpHost, int sftpPort, String directory, File file) throws JSchException, SftpException, FileNotFoundException {
		JSch jsch = new JSch();
		Session     session     = null;
		Channel     channel     = null;
		ChannelSftp channelSftp = null;
		
        session = jsch.getSession(sftpUser,sftpHost,sftpPort);
        session.setPassword(sftpPass);
        java.util.Properties config = new java.util.Properties();
        config.put("StrictHostKeyChecking", "no");
        session.setConfig(config);
        session.connect();
        channel = session.openChannel("sftp");
        channel.connect();
        channelSftp = (ChannelSftp)channel;
        channelSftp.cd(directory);
        channelSftp.put(new FileInputStream(file), file.getName());
	}
}
