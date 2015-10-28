/**
 * Admin's setup - Over Head Type detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.overheadtype.OverHeadTypeModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.OverHeadType' ],
	alias : 'viewmodel.setup-overheadtype-viewmodel',
	stores : {
		/* Over Head Type store declaration */
		setupOverheadTypeList : {
			model : 'CapsPay.model.setup.OverHeadType',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'overheadTypeController/getOverheadTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});