package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.WcType;

public interface WcTypeDao {
	List<WcType> getAllWcTypeList(String contractType);
}
