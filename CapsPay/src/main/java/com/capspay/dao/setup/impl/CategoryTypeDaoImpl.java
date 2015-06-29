package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.model.setup.CategoryType;

/**
 * DB layer for cc_cat_type(CategoryType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class CategoryTypeDaoImpl implements CategoryTypeDao {

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<CategoryType> getCategoryTypeList(Long ideor) {
		return (List<CategoryType>) this.sessionFactory.getCurrentSession()
				.createCriteria(CategoryType.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("ideor", ideor))
				.addOrder(Order.asc("catType"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update CategoryType data to database .
	 */
	@Override
	public CategoryType saveOrUpdateCategoryType(CategoryType categoryType) {
		Serializable idcattype = null;
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete CategoryType if idcattype is already exist
		if (categoryType.getId() != null) {
			session.update(categoryType);
			idcattype = categoryType.getId();
		} else { // save CategoryType in case of new or copy
			idcattype = session.save(categoryType);
		}
		Object obj = session.get(CategoryType.class, idcattype);
		CategoryType categoryTypeObj = (CategoryType) obj;
		return categoryTypeObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
