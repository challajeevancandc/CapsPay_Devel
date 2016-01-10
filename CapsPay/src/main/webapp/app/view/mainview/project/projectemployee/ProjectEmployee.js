/**
 * Main's Project - Project Employees view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployee',
{
	extend : 'Ext.container.Container',
	xtype : 'project-projectemployee',
	title : 'Project Employees',
	requires : [
			'Ext.container.Container',
			'Ext.grid.filters.Filters',
			'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController',
			'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeModel',
			'CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm' ],
	controller : 'project-projectemployee-viewctrl',
	viewModel : {
		type : 'project-projectemployee-viewmodel'
	},
	// added property to get the grid object and form xtype
	// dynamically
	gridReference : 'projectEmployeeGrid',
	formReference : 'projectEmployeeForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		modelName : 'CapsPay.model.project.ProjectEmployee',
		reference : 'projectEmployeeGrid',
		//titleText : 'Project Employees',
		enablePaging : {
			storeName : '{projectEmployeesList}'
		},
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'Project Employee Id',
			hidden : true,
			minWidth : 100,
			flex : 1,
			dataIndex : 'projectEmployeeId'
		}, {
			text : 'Update Count',
			minWidth : 200,
			hidden:true,
			// flex : 1,
			dataIndex : 'updateCount'
		},{
			text : 'Last Name',
			minWidth : 250,
			// flex : 1,
			dataIndex : 'lastName'
		},{
			text : 'First Name',
			minWidth : 180,
			// flex : 1,
			dataIndex : 'firstName'
		},{
			text : 'SSN',
			minWidth : 80,
			// flex : 1,
			dataIndex : 'ssn'
		},{
			text : 'Union Id',
			minWidth : 80,
			// flex : 1,
			dataIndex : 'unionId'
		},{
			text : 'Schedule Code',
			minWidth : 120,
			// flex : 1,
			dataIndex : 'scheduleCode'
		},{
			text : 'Project Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'projectId'
		},{
			text : 'Employee Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'employeeId'
		},{
			text : 'Contract Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'contractId'
		},{
			text : 'Contract Union Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'contractUnionId'
		},{
			text : 'Hire Location Id',
			minWidth : 100,
			hidden:true,
			// flex : 1,
			dataIndex : 'hireLocationId'
		},{
			text : 'Schedule Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'contractUnionScheduleId'
		},{
			text : 'Wcomp Type Code',
			minWidth : 100,
			hidden:true,
			// flex : 1,
			dataIndex : 'workersCompensationType'
		},{
			text : 'On Producer Week',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'isOnProducerWeek'
		},{
			text : 'Overtime Exempt',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'isOvertimeExempt'
		},{
			text : 'Restrict To 8 Per Day',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'isRestrictTo8PerDay'
		},{
			text : 'OccUpdateCount',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'occUpdateCount'
		},{
			text : 'Occupation Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'projectEmployeeOccupationId'
		},{
			text : 'Effective Date',
			minWidth : 70,
			hidden:true,
			// flex : 1,
			dataIndex : 'effectiveDate'
		},{
			text : 'Occ Code',
			minWidth : 200,
			// flex : 1,
			dataIndex : 'scheduleCode'
		},{
			text : 'Schedule Occupation Id',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'contractUnionScheduleOccupationId'
		},{
			text : 'Pay Rate',
			minWidth : 140,
			hidden:true,
			// flex : 1,
			dataIndex : 'payRate'
		},{
			text : 'Rate Units',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'rateUnits'
		},{
			text : 'Hourly Pay Rate',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'hourlyPayRate'
		},{
			text : 'Hourly Ot Rate',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'hourlyOtRate'
		},{
			text : 'Min Call Hrs',
			minWidth : 70,
			hidden:true,
			// flex : 1,
			dataIndex : 'minimumCallHours'
		},{
			text : 'Guarantee Days',
			minWidth : 70,
			hidden:true,
			// flex : 1,
			dataIndex : 'guaranteeDays'
		},{
			text : 'Guarantee Hours',
			minWidth : 70,
			hidden:true,
			// flex : 1,
			dataIndex : 'guaranteeHours'
		},{
			text : 'Tk1 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk1Default'
		},{
			text : 'Tk2 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk2Default'
		},{
			text : 'Tk3 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk3Default'
		},{
			text : 'Tk4 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk4Default'
		},{
			text : 'Tk5 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk5Default'
		},{
			text : 'Tk6 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk6Default'
		},{
			text : 'Tk7 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk7Default'
		},{
			text : 'Tk8 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk8Default'
		},{
			text : 'Tk9 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk9Default'
		},{
			text : 'Tk10 Default',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'tk10Default'
		},{
			text : 'AllowPayBelowScale',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'isAllowPayBelowScale'
		},{
			text : 'PayExpSepCheck',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'isPayExpenseSepCheck'
		},{
			text : 'AmDept',
			minWidth : 40,
			hidden:true,
			// flex : 1,
			dataIndex : 'amDepartment'
		},{
			text : 'PayPremiumOT',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'payPremiumOT'
		},{
			text : 'PayPremiumOTBasedOn',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'payPremiumOTBasedOn'
		},{
			text : 'Prod Fee',
			minWidth : 40,
			hidden:true,
			// flex : 1,
			dataIndex : 'prodFee'
		},{
			text : 'Prod Fee Cap',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'prodFeeCap'
		},{
			text : 'Prod Fee Units',
			minWidth : 60,
			hidden:true,
			// flex : 1,
			dataIndex : 'prodFeeUnits'
		},{
			text : 'Distant Pay Rate',
			minWidth : 100,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantPayRate'
		},{
			text : 'Distant Hourly Pay Rate',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantHourlyPayRate'
		},{
			text : 'Distant Hourly Ot Rate',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantHourlyOtRate'
		},{
			text : 'DistantPayPremiumOT BasedOn',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantPayPremiumOTBasedOn'
		},{
			text : 'Distant Guarantee Days',
			minWidth : 100,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantGuaranteeDays'
		},{
			text : 'Distant Guarantee Hours',
			minWidth : 100,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantGuaranteeHours'
		},{
			text : 'Distant Prod Fee',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantProdFee'
		},{
			text : 'Distant Prod Fee Cap',
			minWidth : 90,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantProdFeeCap'
		},{
			text : 'Distant Tk1 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk1Default'
		},{
			text : 'Distant Tk2 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk2Default'
		},{
			text : 'Distant Tk3 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk3Default'
		},{
			text : 'Distant Tk4 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk4Default'
		},{
			text : 'Distant Tk5 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk5Default'
		},{
			text : 'Distant Tk6 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk6Default'
		},{
			text : 'Distant Tk7 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk7Default'
		},{
			text : 'Distant Tk8 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk8Default'
		},{
			text : 'Distant Tk9 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk9Default'
		},{
			text : 'Distant Tk10 Default',
			minWidth : 120,
			hidden:true,
			// flex : 1,
			dataIndex : 'distantTk10Default'
		},{
			text : 'Card Number',
			minWidth : 80,
			hidden:true,
			// flex : 1,
			dataIndex : 'cardNumber'
		},{
			text : 'Active',
			minWidth : 50,
			hidden:true,
			// flex : 1,
			dataIndex : 'isActive'
		}],
		bind : {
			store : '{projectEmployeesList}'
		},
		flex : 1
	}, {
		xtype : 'project-projectemployeeform',
		region : 'south',
		url : 'projectEmployeeController/saveOrUpdateProjectEmployee',
		flex : 4,
		maxHeight : 510,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		isCopyBtn : false,
		permissionType : 'EmProjectEmployee',
		reference : 'projectEmployeeForm'
	} ],
	listeners:{
		afterrender : 'onProjectEmployeeViewRender'
	}
});