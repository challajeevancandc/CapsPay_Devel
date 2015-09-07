package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.model.setup.CategoryType;

/**
 * DB layer for cc_cat_type(CategoryType) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class CategoryTypeDaoImpl implements CategoryTypeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(CategoryTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<CategoryType> getCategoryTypeList(Long ideor) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeList");
		return (List<CategoryType>) entityManager
				.createNamedQuery(CategoryType.GET_CATEGORY_TYPE_LIST);
		/*
		 * return (List<CategoryType>) this.sessionFactory.getCurrentSession()
		 * .createCriteria(CategoryType.class) .add(Restrictions.ne("deleted",
		 * 1)) .add(Restrictions.eq("ideor", ideor))
		 * .addOrder(Order.asc("catType"))
		 * .addOrder(Order.asc("description")).list();
		 */
	}

	/**
	 * saving or update CategoryType data to database .
	 */
	@Override
	public CategoryType saveOrUpdateCategoryType(CategoryType categoryType) {
		/*
		 * Serializable idcattype = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("CategoryTypeDaoImpl -> saveOrUpdateCategoryType"); try {
		 * // To update/delete CategoryType if idcattype is already exist if
		 * (categoryType.getId() != null) {
		 * logger.info("CategoryTypeDaoImpl -> Update CategoryType");
		 * session.update(categoryType); idcattype = categoryType.getId(); }
		 * else { // save CategoryType in case of new or copy
		 * logger.info("CategoryTypeDaoImpl -> save CategoryType"); idcattype =
		 * session.save(categoryType); } } catch (Exception e) {
		 * e.printStackTrace(); } Object obj = session.get(CategoryType.class,
		 * idcattype); CategoryType categoryTypeObj = (CategoryType) obj;
		 */
		return null;
	}

	/**
	 * to get the all CategoryType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCategoryTypeComboList(Long ideor,
			String filterParam) {
		ArrayList<Object[]> categoryTypeArray = new ArrayList<Object[]>();
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeComboList");
		try {
			return (List<Object[]>) entityManager
					.createNamedQuery(CategoryType.GET_CATEGORY_TYPE_COMBO_LIST);
			/*
			 * List<Object[]> categoryTypeList = this.sessionFactory
			 * .getCurrentSession() .createCriteria(CategoryType.class)
			 * .setProjection( Projections.projectionList()
			 * .add(Projections.property("id"))
			 * .add(Projections.property("catType"))
			 * .add(Projections.property("description")))
			 * .add(Restrictions.eq("ideor", ideor))
			 * .add(Restrictions.ne("deleted", 1))
			 * .addOrder(Order.asc("catType"))
			 * .addOrder(Order.asc("description")).list(); Iterator<Object[]> it
			 * = categoryTypeList.iterator(); while (it.hasNext()) { Object[]
			 * categoryTypeObj = (Object[]) it.next();
			 * categoryTypeArray.add(categoryTypeObj); }
			 */
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeArray;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
