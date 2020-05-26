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
	
	public abstract void sendToQueue(String obj);

}
