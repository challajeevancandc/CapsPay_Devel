/**
 * Main's Project - Project Employees view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployee', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectemployee',
	title : 'Project Employees',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeModel', 'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm', 'CapsPay.view.common.CustomGrid','CapsPay.view.common.CustomForm'],
	controller : 'project-projectemployee-viewctrl',
	viewModel : {
		type : 'project-projectemployee-viewmodel'
	},
	// added property to get the grid object and form xtype dynamically
	gridReference : 'projectEmployeeGrid',
	formReference : 'projectEmployeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'center',
		xtype : 'customgrid',
		enableGridFilter : true,
		modelName : 'CapsPay.model.project.ProjectEmployee',
		reference : 'projectEmployeeGrid',
		selModel : {
			selType : 'checkboxmodel',
			injectCheckbox:0,
			listeners: {
				selectionchange: 'onProjectGridRecordSelect'
			}
		},
		enablePaging : {
			storeName : '{projectEmployeesList}'
		},

		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Project Employee Id',
			hidden : true,
			minWidth : 100,
			dataIndex : 'projectEmployeeId'
		}, {
			text : 'Update Count',
			minWidth : 200,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Last Name',
			minWidth : 250,
			dataIndex : 'lastName',
			filterField : true
		}, {
			text : 'First Name',
			minWidth : 180,
			dataIndex : 'firstName',
			filterField : true
		}, {
			text : 'SSN',
			minWidth : 80,
			dataIndex : 'ssn',
			filterField : true
		}, {
			text : 'Union Id',
			minWidth : 80,
			dataIndex : 'unionId',
			filterField : true
		}, {
			text : 'Schedule Code',
			minWidth : 120,
			dataIndex : 'scheduleCode',
			filterField : true
		}, {
			text : 'Project Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'projectId'
		}, {
			text : 'Employee Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'clientEmployeeId'
		}, {
			text : 'Contract Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractId'
		}, {
			text : 'Contract Union Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionId'
		}, {
			text : 'Hire Location Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'hireLocationId'
		}, {
			text : 'Schedule Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionScheduleId'
		}, {
			text : 'Wcomp Type Code',
			minWidth : 100,
			hidden : true,
			dataIndex : 'workersCompensationType'
		}, {
			text : 'On Producer Week',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isOnProducerWeek'
		}, {
			text : 'Overtime Exempt',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isOvertimeExempt'
		}, {
			text : 'Restrict To 8 Per Day',
			minWidth : 80,
			hidden : true,
			dataIndex : 'isRestrictTo8PerDay'
		}, {
			text : 'OccUpdateCount',
			minWidth : 50,
			hidden : true,
			dataIndex : 'occUpdateCount'
		}, {
			text : 'Occupation Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'occupationId'
		}, {
			text : 'Effective Date',
			minWidth : 70,
			hidden : true,
			dataIndex : 'effectiveDate'
		}, {
			text : 'Occ Code',
			minWidth : 200,
			dataIndex : 'occupationCode',
			filterField : true
		}, {
			text : 'Schedule Occupation Id',
			minWidth : 50,
			hidden : true,
			dataIndex : 'contractUnionScheduleOccupationId'
		}, {
			text : 'Pay Rate',
			minWidth : 140,
			hidden : true,
			dataIndex : 'payRate'
		}, {
			text : 'Rate Units',
			minWidth : 50,
			hidden : true,
			dataIndex : 'rateUnits'
		}, {
			text : 'Hourly Pay Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'hourlyPayRate'
		}, {
			text : 'Hourly Ot Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'hourlyOtRate'
		}, {
			text : 'Min Call Hrs',
			minWidth : 70,
			hidden : true,
			dataIndex : 'minimumCallHours'
		}, {
			text : 'Guarantee Days',
			minWidth : 70,
			hidden : true,
			dataIndex : 'guaranteeDays'
		}, {
			text : 'Guarantee Hours',
			minWidth : 70,
			hidden : true,
			dataIndex : 'guaranteeHours'
		}, {
			text : 'Tk1 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk1DefaultColumn',
			dataIndex : 'tk1Default'
		}, {
			text : 'Tk2 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk2DefaultColumn',
			dataIndex : 'tk2Default'
		}, {
			text : 'Tk3 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk3DefaultColumn',
			dataIndex : 'tk3Default'
		}, {
			text : 'Tk4 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk4DefaultColumn',
			dataIndex : 'tk4Default'
		}, {
			text : 'Tk5 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk5DefaultColumn',
			dataIndex : 'tk5Default'
		}, {
			text : 'Tk6 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk6DefaultColumn',
			dataIndex : 'tk6Default'
		}, {
			text : 'Tk7 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk7DefaultColumn',
			dataIndex : 'tk7Default'
		}, {
			text : 'Tk8 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk8DefaultColumn',
			dataIndex : 'tk8Default'
		}, {
			text : 'Tk9 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk9DefaultColumn',
			dataIndex : 'tk9Default'
		}, {
			text : 'Tk10 Default',
			minWidth : 80,
			hidden : true,
			reference : 'tk10DefaultColumn',
			dataIndex : 'tk10Default'
		}, {
			text : 'AllowPayBelowScale',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isAllowPayBelowScale'
		}, {
			text : 'PayExpSepCheck',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isPayExpenseSepCheck'
		}, {
			text : 'AmDept',
			minWidth : 40,
			hidden : true,
			dataIndex : 'amDepartment'
		}, {
			text : 'PayPremiumOT',
			minWidth : 50,
			hidden : true,
			dataIndex : 'payPremiumOT'
		}, {
			text : 'PayPremiumOTBasedOn',
			minWidth : 80,
			hidden : true,
			dataIndex : 'payPremiumOTBasedOn'
		}, {
			text : 'Prod Fee',
			minWidth : 40,
			hidden : true,
			dataIndex : 'prodFee'
		}, {
			text : 'Prod Fee Cap',
			minWidth : 50,
			hidden : true,
			dataIndex : 'prodFeeCap'
		}, {
			text : 'Prod Fee Units',
			minWidth : 60,
			hidden : true,
			dataIndex : 'prodFeeUnits'
		}, {
			text : 'Distant Pay Rate',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantPayRate'
		}, {
			text : 'Distant Hourly Pay Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantHourlyPayRate'
		}, {
			text : 'Distant Hourly Ot Rate',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantHourlyOtRate'
		}, {
			text : 'DistantPayPremiumOT BasedOn',
			minWidth : 120,
			hidden : true,
			dataIndex : 'distantPayPremiumOTBasedOn'
		}, {
			text : 'Distant Guarantee Days',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantGuaranteeDays'
		}, {
			text : 'Distant Guarantee Hours',
			minWidth : 100,
			hidden : true,
			dataIndex : 'distantGuaranteeHours'
		}, {
			text : 'Distant Prod Fee',
			minWidth : 80,
			hidden : true,
			dataIndex : 'distantProdFee'
		}, {
			text : 'Distant Prod Fee Cap',
			minWidth : 90,
			hidden : true,
			dataIndex : 'distantProdFeeCap'
		}, {
			text : 'Distant Tk1 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk1DefaultColumn',
			dataIndex : 'distantTk1Default'
		}, {
			text : 'Distant Tk2 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk2DefaultColumn',
			dataIndex : 'distantTk2Default'
		}, {
			text : 'Distant Tk3 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk3DefaultColumn',
			dataIndex : 'distantTk3Default'
		}, {
			text : 'Distant Tk4 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk4DefaultColumn',
			dataIndex : 'distantTk4Default'
		}, {
			text : 'Distant Tk5 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk5DefaultColumn',
			dataIndex : 'distantTk5Default'
		}, {
			text : 'Distant Tk6 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk6DefaultColumn',
			dataIndex : 'distantTk6Default'
		}, {
			text : 'Distant Tk7 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk7DefaultColumn',
			dataIndex : 'distantTk7Default'
		}, {
			text : 'Distant Tk8 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk8DefaultColumn',
			dataIndex : 'distantTk8Default'
		}, {
			text : 'Distant Tk9 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk9DefaultColumn',
			dataIndex : 'distantTk9Default'
		}, {
			text : 'Distant Tk10 Default',
			minWidth : 120,
			hidden : true,
			reference : 'distantTk10DefaultColumn',
			dataIndex : 'distantTk10Default'
		}, {
			text : 'Card Number',
			minWidth : 80,
			hidden : true,
			dataIndex : 'cardNumber'
		}, {
			text : 'Active',
			minWidth : 50,
			hidden : true,
			dataIndex : 'isActive'
		},{
			text : 'Notes',
			minWidth : 50,
			hidden : true,
			dataIndex : 'notes'
		},{
			text : 'Employee Type',
			minWidth : 180,
			dataIndex : 'employeeType',
			filterField : true
		},{
			text : 'Corporation Name',
			minWidth : 180,
			dataIndex : 'corporationName',
			filterField : true
		
		}],
		bind : {
			store : '{projectEmployeesList}'
		},
		flex : 1,
		listeners : {
			headerclick : 'onSelectedAllPEmployeeCheckBox'
		}
	}, {
		xtype : 'project-projectemployeeform',
		region : 'south',
		url : 'projectEmployeeController/saveOrUpdateProjectEmployee',
		flex : 3,
		maxHeight : 450,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'EmProjectEmployee',
		reference : 'projectEmployeeForm'
	}],
	listeners : {
		afterrender : 'onProjectEmployeeViewRender'
	}
});