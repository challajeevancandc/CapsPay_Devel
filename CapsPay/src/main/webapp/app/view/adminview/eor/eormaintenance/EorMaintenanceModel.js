/**
 * Eor - Eor maintenance detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-maintenance-viewmodel',
	requires : [ 'CapsPay.model.eor.Eor', 'CapsPay.model.eor.EorStatus' ],
	stores : {
		eorMaintenanceList : {
			model : 'CapsPay.model.eor.Eor',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'eorController/getEorList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		eorStatusList : {
			model : 'CapsPay.model.eor.EorStatus',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'eorController/getEorStatusList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});