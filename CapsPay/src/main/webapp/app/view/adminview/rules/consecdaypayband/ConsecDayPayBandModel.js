/**
 * This class is the view model for the Consec Day Pay Band view of the application.
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.adminview.rules.consecdaypayband.ConsecDayPayBandModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.ConsecDayPayBand'],
	alias : 'viewmodel.rules-consecdaypayband-viewmodel',
	stores : {
		/* Consec Day Pay Band store declaration */
		consecDayPayBandList : {
			model : 'CapsPay.model.rules.ConsecDayPayBand',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'consecDayPayBandController/getConsecDayPayBandList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		consecDayPayBandEfectiveDateComboList : {
			fields : [{
				name : 'id',
				type : 'int'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'consecDayPayBandController/getConsecDayPayBandEfectiveDateComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	/* declaration end */
	}
});