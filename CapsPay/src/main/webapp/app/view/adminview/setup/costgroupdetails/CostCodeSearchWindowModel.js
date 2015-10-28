/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostCodeSearchWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.CostCode' ],
	alias : 'viewmodel.setup-costgroupdetails-costcodesearch-viewmodel',
	stores : {
		/* CostGroupDetails store declaration */
		costCodeSearchList : {
			model : 'CapsPay.model.setup.CostCode',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'costCodeController/getCostCodeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});