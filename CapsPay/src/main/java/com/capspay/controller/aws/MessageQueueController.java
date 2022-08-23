package com.capspay.controller.aws;


import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.service.common.MessageQueueService;

/**
 * 
 * @author vyella
 *
 */
@RestController
public class MessageQueueController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MessageQueueController.class);

	@Autowired
	private MessageQueueService messageQueueService;
	
	
	@RequestMapping(value = "/messageQueueController/purgeAll", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	boolean purgeAll(String status) throws Exception {
		logger.info("MessageQueuController -> purgeAll");
		return this.messageQueueService.purgeAll(status);
	}
	

}