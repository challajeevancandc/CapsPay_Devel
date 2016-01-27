/**
 * Hour Timecard employee search viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.DeductionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-deduction-viewmodel',
	requires : ['CapsPay.model.eor.EorEmployee', 'CapsPay.model.timecard.Deduction'],
	stores : {
		timecardDeductionList : {
			model : 'CapsPay.model.timecard.Deduction',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionController/getTimecardDeductionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		deductionTypeComboList : {
			fields : [ {name : 'deductionTypeId', type : 'int'}, {name : 'deductionType', type : 'string'}, {name : 'description', type : 'string'}, {name : 'isBillableDeduction', type : 'int'}],
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'deductionController/getTimecardDeductionTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			},
			listeners : {
				load : 'onDeductionTypeLoad'
			}
		},
		calculatedOnComboList : {
			fields : [ 'calculatedOn', 'calculatedOnDescription' ],
			data : [ {
				"calculatedOn" : "G",
				"calculatedOnDescription" : "Gross"
			}, {
				"calculatedOn" : "TG",
				"calculatedOnDescription" : "Taxable Gross"
			}, {
				"calculatedOn" : "PG",
				"calculatedOnDescription" : "Pensionable Gross"
			}, {
				"calculatedOn" : "SG",
				"calculatedOnDescription" : "Scale Gross"
			}, {
				"calculatedOn" : "STG",
				"calculatedOnDescription" : "Straight Time Gross"
			}, {
				"calculatedOn" : "STH",
				"calculatedOnDescription" : "Straight Time Hours"
			}, {
				"calculatedOn" : "H",
				"calculatedOnDescription" : "Hours"
			}, {
				"calculatedOn" : "D",
				"calculatedOnDescription" : "Day"
			}, {
				"calculatedOn" : "F",
				"calculatedOnDescription" : "Flat"
			}
			]
		},
		calculatedByComboList : {
			fields : [ 'calculatedBy', 'calculatedByDescription' ],
			data : [ {
				"calculatedBy" : "P",
				"calculatedByDescription" : "Percentage"
			}, {
				"calculatedBy" : "F",
				"calculatedByDescription" : "Flat"
			}
			]
		},
		clientProdJobNumberComboList : {
			model : 'CapsPay.model.client.ClientProdJobNumber',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientProdJobNumberController/getClientProdJobNumberComboListForTimecard',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});