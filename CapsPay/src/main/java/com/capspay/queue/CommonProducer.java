/**
 * 
 */
package com.capspay.queue;

import org.springframework.stereotype.Component;

/**
 * @author vyella
 *
 */
@Component
public abstract class CommonProducer {
	public abstract boolean checkRabbitStatus()throws Exception ;

	public abstract void sendToQueue(String obj, String type, Priority priority)throws Exception ;

}
