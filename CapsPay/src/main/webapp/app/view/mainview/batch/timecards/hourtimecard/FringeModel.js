/**
 * Timecard fringe viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.FringeModel', {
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