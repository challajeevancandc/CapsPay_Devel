/**
 * 
 */
package com.capspay.config;

import java.util.Properties;

import org.apache.ibatis.executor.Executor;
import org.apache.ibatis.mapping.MappedStatement;
import org.apache.ibatis.plugin.Interceptor;
import org.apache.ibatis.plugin.Intercepts;
import org.apache.ibatis.plugin.Invocation;
import org.apache.ibatis.plugin.Plugin;
import org.apache.ibatis.plugin.Signature;
import org.apache.ibatis.session.ResultHandler;
import org.apache.ibatis.session.RowBounds;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.security.UserDao;

/**
 * @author vyella
 *
 */

@Intercepts(value=
{   @Signature(type = Executor.class, method = "query", args = {MappedStatement.class, Object.class, RowBounds.class, ResultHandler.class}),
    @Signature(type = Executor.class, method = "update", args = {MappedStatement.class, Object.class})
})
@Component
public class MybatisInterceptor implements Interceptor {
	private Properties properties = new Properties();
	
	@Autowired
	UserDao userDao;

	@Override
	public Object intercept(Invocation invocation) throws Throwable {
		MappedStatement ms = (MappedStatement) invocation.getArgs()[0];
		//ObjectMapper mapper = new ObjectMapper();
		//mapper.setVisibility(PropertyAccessor.FIELD, Visibility.ANY);
		//Object obj = invocation.getArgs()[0];
		//System.out.println(ms.getId() + " , " + ms.getResource());
		userDao.saveXMLInfoLog(ms.getId() ,  ms.getResource());
		
		// implement pre-processing if needed
		Object returnObject = invocation.proceed();
		// implement post-processing if needed
		return returnObject;
	}

	@Override
	public void setProperties(Properties properties) {
		//System.out.println("test");
		//this.properties = properties;
	}

	 public Object plugin(Object target) {
		    return Plugin.wrap(target, this);
	 }
}