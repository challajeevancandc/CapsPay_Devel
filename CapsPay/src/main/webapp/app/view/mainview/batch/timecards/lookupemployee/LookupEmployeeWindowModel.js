/**
 * TC's setup - Lookup Employee viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.lookupemployee.LookupEmployeeWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.project.LookupEmployee'],
	alias : 'viewmodel.batch-lookupemployee-viewmodel',
	stores : {
		/* Employee store declaration */
		lookupEmployeeList : {
			model : 'CapsPay.model.project.LookupEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'timecardController/getLookupEmployeeSearchList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});