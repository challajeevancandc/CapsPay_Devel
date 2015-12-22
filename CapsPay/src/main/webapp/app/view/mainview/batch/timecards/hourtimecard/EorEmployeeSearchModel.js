/**
 * Hour Timecard employee search viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.EorEmployeeSearchModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.timecard-eoremployeesearch-viewmodel',
	requires : ['CapsPay.model.eor.EorEmployee'],
	stores : {
		// for Employee Search Combo
		eorEmployeeSearchComboList : {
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
		eorEmpolyeeSearchList : {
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