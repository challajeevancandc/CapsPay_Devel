/**
 * Admin's rules - Fringe Type  viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.fringetype.FringeTypeModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.FringeType' ],
	alias : 'viewmodel.rules-fringetype-viewmodel',
	stores : {
		/* FringeType store declaration */
		fringeTypeList : {
			model : 'CapsPay.model.rules.FringeType',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeTypeController/getFringeTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});