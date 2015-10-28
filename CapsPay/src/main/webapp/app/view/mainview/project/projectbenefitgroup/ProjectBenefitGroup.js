/**
 * Main's project - Project Benefit Group view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroup', {
	extend : 'Ext.container.Container',
	xtype : 'project-projectbenefitgroup',
	title : 'Project Benefit Group',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupController',
			'CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupForm',
			'CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupModel' ],
	controller : 'project-projectbenefitgroup-viewctrl',
	viewModel : {
		type : 'project-projectbenefitgroup-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'projectBenefitGroupGrid',
	formReference : 'projectBenefitGroupForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'customgrid',
		region : 'center',
		reference : 'projectBenefitGroupGrid',
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idproject Benefit Grp',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Update DateTime',
			minWidth : 150,
			hidden : true,
			dataIndex : 'updateDatetime',
			flex : 1
		}, {
			text : 'Update User',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateUser'
		}, {
			text : 'Update Count',
			dataIndex : 'updateCount',
			minWidth : 100,
			flex : 1,
			hidden : true
		}, {
			text : 'Benefit Grp',
			dataIndex : 'benefitGrp',
			minWidth : 150
//			flex : 1
		}, {
			text : 'Description',
			dataIndex : 'description',
			minWidth : 230
//			flex : 1
		}, {
			text : 'Benefit Grp Id',
			dataIndex : 'benefitGrpId',
			minWidth : 130
//			flex : 1
		}, {
			text : 'Picture Length',
			dataIndex : 'pictureLength',
			minWidth : 130
//			flex : 1
		}, {
			text : 'Other Rate',
			dataIndex : 'otherRate',
			minWidth : 110
//			flex : 1
		}, {
			text : 'Benefit Project',
			dataIndex : 'benefitProject',
//			hidden : true,
			minWidth : 150
//			flex : 1
		}, {
			text : 'Benefit Sub Project',
			dataIndex : 'benefitSubProject',
			minWidth : 150
//			flex : 1
		}, {
			text : 'IdBenefitGroup',
			dataIndex : 'idBenefitGroup',
			hidden : true,
			minWidth : 100
		} ],
		bind : {
			store : '{projectBenefitGroupList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'project-projectbenefitgroupform',
		url : '',
		region : 'south',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		reference : 'projectBenefitGroupForm'
	} ]
});