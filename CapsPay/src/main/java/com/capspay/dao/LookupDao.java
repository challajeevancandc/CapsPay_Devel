package com.capspay.dao;

import java.util.List;

import com.capspay.model.Lookup;

public interface LookupDao {
	List<Lookup> getAllLookupDetails();
	void addLookupForm(Lookup lookup);
}
