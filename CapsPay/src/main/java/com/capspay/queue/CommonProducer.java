/**
 * 
 */
package com.capspay.queue;

import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;

/**
 * @author vyella
 *
 */
@Component
public abstract class CommonProducer {

	public abstract boolean sendToQueue(String obj, String type, Priority priority)throws Exception ;

}
