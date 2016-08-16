/**
 * Admin's setup - Category Type detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.setup.categorytype.CategoryTypeModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.CategoryType'],
	alias : 'viewmodel.setup-categorytype-viewmodel',
	stores : {
		/* Category Type store declaration */
		setupCategoryTypeList : {
			model : 'CapsPay.model.setup.CategoryType',
			autoLoad : false,
			/*
			 * remoteSort:true, remoteFilter:true,
			 */
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'categoryTypeController/getCategoryTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});