/**
 * Eor - Eor maintenance detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.eor-maintenancedetail-viewmodel',
	requires : [ 'CapsPay.model.eor.Eor' ],
	stores : {
		eorMaintenanceList : {
			model : 'CapsPay.model.eor.Eor',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Employees.json',
				reader : {
					type : 'json',
					rootProperty : 'employees'
				}
			}
		},
		w2PeriodInformationList : {
			fields : [ {
				name : 'year'
			}, {
				name : 'status'
			} ],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : CapsPay.util.Helper.getServicePath() + 'Employees.json',
				reader : {
					type : 'json',
					rootProperty : 'employees'
				}
			}
		}
	}

});