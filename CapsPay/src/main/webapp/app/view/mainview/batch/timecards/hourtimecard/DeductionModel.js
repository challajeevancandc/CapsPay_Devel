/**
 * Hour Timecard employee search viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.DeductionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-deduction-viewmodel',
	requires : ['CapsPay.model.eor.EorEmployee', 'CapsPay.model.batch.timecard.Deduction'],
	stores : {
		timecardDeductionList : {
			model : 'CapsPay.model.batch.timecard.Deduction',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getTimecardDeductionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		deductionTypeComboList : {
			fields : [ 'empSearch', 'empSearchParam' ],
			data : [ {
				"empSearch" : "employeeId",
				"empSearchParam" : "Employee#"
			}, {
				"empSearch" : "SSN",
				"empSearchParam" : "SSN#"
			}, {
				"empSearch" : "SSN4LastName",
				"empSearchParam" : "Last 4 of SSN# + Last Name"
			}, {
				"empSearch" : "Names",
				"empSearchParam" : "Last Name, First Name"
			}, {
				"empSearch" : "Phone",
				"empSearchParam" : "Phone"
			}, {
				"empSearch" : "Corp",
				"empSearchParam" : "Corporation name"
			}, {
				"empSearch" : "CorpFedId",
				"empSearchParam" : "Corporation Federal ID"
			}
			]
		},
		calculatedOnComboList : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		calculatedByComboList : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientProdJobNumberComboList : {
			model : 'CapsPay.model.eor.EorEmployee',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getEmployeeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});