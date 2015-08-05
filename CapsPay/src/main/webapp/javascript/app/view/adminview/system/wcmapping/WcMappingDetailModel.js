/**
 * This class is the view model for the W/c Mapping detail view of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wcmapping.WcMappingDetailModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.system-wcmapping-viewmodel',
    requires:['CapsPay.model.system.WcMapping'],
	stores:{
		systemWcMappingList : {
			model : 'CapsPay.model.system.WcMapping',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'wcMappingController/getAllWcMappingList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},

		systemWcTypeList : {
			model : 'CapsPay.model.system.WcType',
			//	 autoLoad: true,
			proxy : {
				type : 'ajax',
				url : 'wcTypeController/getAllWcTypeList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		}
	}
   
});