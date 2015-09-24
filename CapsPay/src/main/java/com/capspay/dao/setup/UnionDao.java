package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.Union;

public interface UnionDao {

	List<Union> getUnionList();

	Union saveOrUpdateUnion(Union union);

	List<Object[]> getUnionComboList(String filterParam);
}
