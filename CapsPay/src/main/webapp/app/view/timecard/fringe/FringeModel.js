/**
 * Timecard fringe viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.timecard.fringe.FringeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-fringe-viewmodel',
	requires : ['CapsPay.model.timecard.Fringe'],
	stores : {
		timecardFringeList : {
			model : 'CapsPay.model.timecard.Fringe',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'fringeController/getTimecardFringeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedByComboList : {
			fields : [ 'calculatedBy', 'calculatedBy' ],
			data : [ {
				"calculatedBy" : "%",
				"calculatedBy" : "%"
			}, {
				"calculatedBy" : "FLATD",
				"calculatedBy" : "FLATD"
			}, {
				"calculatedBy" : "FLATH",
				"calculatedBy" : "FLATH"
			}
			]
		}
	/* declaration end */
	}
});