/**
 * Admin's eor - GL Account detail viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.eor.glaccount.GLAccountModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.eor.GLAccount' ],
	alias : 'viewmodel.eor-glaccount-viewmodel',
	stores : {
		/* GLAccount store declaration */
		eorGlAccountList : {
			model : 'CapsPay.model.eor.GLAccount',
			autoLoad : true,
			autoDestroy : true,
			 remoteSort:true,
			 pageSize: 100,//Helper.getDefaultPageSize(),
			 startIndex: 0,
			 remoteFilter:false,
			 sorters:[{
				 property:'glAccount',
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