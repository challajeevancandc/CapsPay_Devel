package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientsDao;
import com.capspay.model.client.Clients;

/**
 * DB layer for cl_client(Clients) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientsDaoIpml implements ClientsDao {

	private static final Logger logger = LoggerFactory
			.getLogger(ClientsDaoIpml.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get Clients list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getClientsComboList(Long ideor) {
		logger.info("ClientsDaoIpml -> getClientsComboList");
		ArrayList<Object[]> clientsArray = new ArrayList<Object[]>();
		try {
			List<Object[]> clientsList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(Clients.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("clientName"))
									.add(Projections.property("amCustomerNum"))
									.add(Projections.property("idTrackingKeySet")))
					.add(Restrictions.ne("deleted", 1))
					.add(Restrictions.eq("isActive", 1))
					.add(Restrictions.eq("ideor", ideor))
					.addOrder(Order.asc("clientName")).list();
			Iterator<Object[]> it = clientsList.iterator();
			while (it.hasNext()) {
				Object[] clientsObj = (Object[]) it.next();
				clientsArray.add(clientsObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientsArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
