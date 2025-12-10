package com.capspay.dao.setup.impl;

import com.capspay.dao.setup.FeePeriodDao;
import com.capspay.model.setup.FeePeriod;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.Date;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO implementation for FeePeriod operations
 * Uses MyBatis for all query operations and JPA for persistence
 *
 * @author CAPSPay
 */
@Repository
public class FeePeriodDaoImpl implements FeePeriodDao {

    private static final Logger logger = LoggerFactory.getLogger(FeePeriodDaoImpl.class);
    private final SqlSessionTemplate sessionTemplate;
    @PersistenceContext
    private EntityManager entityManager;

    /**
     * Constructor-based injection
     *
     * @param sessionTemplate SqlSessionTemplate
     */
    public FeePeriodDaoImpl(SqlSessionTemplate sessionTemplate) {
        this.sessionTemplate = sessionTemplate;
    }

    /**
     * Save or update fee period using JPA
     */
    @Override
    public FeePeriod saveOrUpdateFeePeriod(FeePeriod feePeriod) {
        logger.debug("FeePeriodDaoImpl -> saveOrUpdateFeePeriod feePeriodId: {}", feePeriod.getFeePeriodId());
        feePeriod = entityManager.merge(feePeriod);
        entityManager.flush();
        return feePeriod;
    }

    /**
     * Find fee period by ID using MyBatis
     */
    @Override
    public FeePeriod findById(Integer feePeriodId) {
        logger.debug("FeePeriodDaoImpl -> findById feePeriodId: {}", feePeriodId);
        return sessionTemplate.selectOne("feePeriodSqlMap.findById", feePeriodId);
    }

    /**
     * Soft delete fee period by ID using MyBatis
     */
    @Override
    public void deleteFeePeriod(Integer feePeriodId) {
        logger.debug("FeePeriodDaoImpl -> deleteFeePeriod feePeriodId: {}", feePeriodId);
        sessionTemplate.update("feePeriodSqlMap.deleteFeePeriod", feePeriodId);
    }

    /**
     * Get all non-deleted fee periods using MyBatis
     */
    @Override
    public List<FeePeriod> findAllActive() {
        logger.debug("FeePeriodDaoImpl -> findAllActive");
        return sessionTemplate.selectList("feePeriodSqlMap.findAllActive");
    }

    /**
     * Get all non-deleted fee periods filtered by year using MyBatis
     */
    @Override
    public List<FeePeriod> findAllActiveByYear(Integer year) {
        logger.debug("FeePeriodDaoImpl -> findAllActiveByYear year: {}", year);

        // Create start and end dates for the year using java.sql.Date
        Calendar cal = Calendar.getInstance();
        cal.set(year, Calendar.JANUARY, 1, 0, 0, 0);
        cal.set(Calendar.MILLISECOND, 0);
        Date yearStart = new Date(cal.getTimeInMillis());

        cal.set(year, Calendar.DECEMBER, 31, 23, 59, 59);
        cal.set(Calendar.MILLISECOND, 999);
        Date yearEnd = new Date(cal.getTimeInMillis());

        Map<String, Object> parameterMap = new HashMap<>();
        parameterMap.put("yearStart", yearStart);
        parameterMap.put("yearEnd", yearEnd);

        return sessionTemplate.selectList("feePeriodSqlMap.findAllActiveByYear", parameterMap);
    }

    /**
     * Find overlapping fee periods using MyBatis
     * Checks if any existing period overlaps with the given date range
     */
    @Override
    public List<FeePeriod> findOverlappingPeriods(Date startDate, Date endDate, Integer excludeFeePeriodId) {
        logger.debug("FeePeriodDaoImpl -> findOverlappingPeriods startDate: {}, endDate: {}", startDate, endDate);

        Map<String, Object> parameterMap = new HashMap<>();
        parameterMap.put("startDate", startDate);
        parameterMap.put("endDate", endDate);
        parameterMap.put("excludeFeePeriodId", excludeFeePeriodId);

        return sessionTemplate.selectList("feePeriodSqlMap.findOverlappingPeriods", parameterMap);
    }

    /**
     * Get distinct years from start dates of all active fee periods using MyBatis
     */
    @Override
    public List<Integer> findDistinctYears() {
        logger.debug("FeePeriodDaoImpl -> findDistinctYears");
        return sessionTemplate.selectList("feePeriodSqlMap.findDistinctYears");
    }

    /**
     * Find fee period by date - returns period where date falls between start and end dates
     */
    @Override
    public FeePeriod findByDate(Date date) {
        logger.debug("FeePeriodDaoImpl -> findByDate date: {}", date);
        return sessionTemplate.selectOne("feePeriodSqlMap.findByDate", date);
    }
}

