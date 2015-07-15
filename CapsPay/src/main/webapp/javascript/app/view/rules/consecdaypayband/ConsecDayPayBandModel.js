/**
 * This class is the view model for the Consec Day Pay Band view of the
 * application.
 * 
 * @author svangara
 */
Ext.define('CapsPay.view.rules.consecdaypayband.ConsecDayPayBandModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ConsecDayPayBand' ],
	alias : 'viewmodel.rules-consecdaypayband-viewmodel',
	stores : {
		/* Consec Day Pay Band store declaration */
		consecDayPayBandList : {
			model : 'CapsPay.model.rules.ConsecDayPayBand',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : '',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		longDayPenaltyList : {
			model : 'CapsPay.model.rules.ConsecDayPayBand',
			data : [ {
				"id" : "1",
				"value" : "1X"
			}, {
				"id" : "2",
				"value" : "2X"
			}, {
				"id" : "3",
				"value" : "3X"
			}, {
				"id" : "4",
				"value" : "PR"
			}, {
				"id" : "5",
				"value" : "MC"
			}, {
				"id" : "6",
				"value" : "GUAR"
			}, {
				"id" : "7",
				"value" : "None"
			} ]
		},
		dayTypeList : {
			model : 'CapsPay.model.rules.ConsecDayPayBand',
			data : [ {
				"id" : "1",
				"value" : "Hour"
			}, {
				"id" : "2",
				"value" : "Day"
			}, {
				"id" : "3",
				"value" : "Day/2"
			}, {
				"id" : "4",
				"value" : "Day/4"
			} ]
		}
	/* declaration end */
	}
});