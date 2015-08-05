/**
 * Admin's eor - GL Account detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.eor.GLAccount' ],
	alias : 'viewmodel.eor-glaccountdetail-viewmodel',
	stores : {
		/* GLAccount store declaration */
		eorGlAccountDetailList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			 remoteSort:true,
			 pageSize: Helper.getDefaultPageSize(),
			 startIndex: 0,
			 remoteFilter:false,
			 sorters:[{
				 property:'description',
				 direction:'asc'
			 }],
			proxy : {
				type : 'ajax',
				url : 'glAccountController/getGLAccountList',
				simpleSortMode: true,
	            startParam: 'startIndex',
	            limitParam: 'pageSize',
	            sortParam: 'sortColumn',
	            directionParam: 'sortDirection',
	            actionMethods: {
	                read: 'GET'
	            },
	            jsonData:true,
	            reader: {
	                type: 'json',
	                rootProperty: 'data',
	                totalProperty: 'total'
	            }
			}
		}
	/* declaration end */
	}
});