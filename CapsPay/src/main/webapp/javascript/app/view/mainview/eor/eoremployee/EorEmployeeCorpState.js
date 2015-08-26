Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorpState',{
	extend:'Ext.container.Container',
	xtype : 'eor-eoremployee-corpstate',
	margin : '4 0 4 0',
	layout : {
		type : 'hbox',
		pack:'start'
	},
	items : [{
		xtype : 'combo',
		selectOnFocus : true,
		valueField : 'state',
		displayField : 'name',
		queryMode : 'local',
		forceSelection : true,
		width : '20%',
		maxWidth : 150,
		margin : '0 0 0 10',
		bind : {
			store : '{stateList}'
		},
		listConfig : {
			minWidth : 200
		},
		name : 'state'
	},
	{
		xtype : 'customtextfield',
		margin : '0 0 0 15',
		width : '35%',
		maxWidth : 200,
		name : 'corporateName'
	},
	{
		xtype : 'combo',
		selectOnFocus : true,
		valueField : 'idStatus',
		displayField : 'valueStatus',
		emptyText : 'Pick from List', 
		queryMode : 'local',
		forceSelection : true,
		width : '35%',
		maxWidth : 200,
		margin : '0 0 0 5',
		bind : {
			store : '{employeeCorpStateStatusList}'
		},
		name : 'corpStateStatus'
	},{
		xtype : 'button',
		iconCls : 'delete-icon',
		tooltip : 'Clear State',
		margin : '0 0 0 1',
		listeners : {
			click : 'onClearBtnClick'
		}
	}]
});