package com.capspay.dao.login.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.login.LoginDao;
import com.capspay.model.security.User;

@SuppressWarnings("unchecked")
@Repository
public class LoginDaoImpl implements LoginDao {
	private static final Logger logger = LoggerFactory.getLogger(LoginDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Override
	public User getUserByUserName(String userName) {
		logger.info("fetching login details for userName : " + userName);
		User loginUser = null;
		try {
			Query query = entityManager.createNamedQuery(User.GET_USER_BY_USER_NAME);
			query.setParameter("userName", userName);
			List<User> users = query.getResultList();
			if (users != null && !users.isEmpty()) {
				loginUser = (User) users.get(0);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return loginUser;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
