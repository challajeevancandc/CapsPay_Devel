/**
 * Timecard fringe viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.FringeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-fringe-viewmodel',
	requires : ['CapsPay.model.batch.timecard.Fringe'],
	stores : {
		timecardFringeList : {
			model : 'CapsPay.model.batch.timecard.Fringe',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getTimecardFringeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedByComboList : {
			fields : [ 'paramValue', 'paramDescription' ],
			data : [ {
				"paramValue" : "PCT",
				"paramDescription" : "%"
			}, {
				"paramValue" : "FLATD",
				"paramDescription" : "FLATD#"
			}, {
				"paramValue" : "FLATH",
				"paramDescription" : "FLATH"
			}
			]
		}
	/* declaration end */
	}
});