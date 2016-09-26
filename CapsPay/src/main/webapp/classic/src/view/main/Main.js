/**
 * This class is the main view for the application. It is specified in app.js as the
 * "mainView" property. That setting automatically applies the "viewport"
 * plugin causing this view to become the body element (i.e., the viewport).
 *
 * TODO - Replace this content of this view to suite the needs of your application.
 */
Ext.define('CapsPay.view.main.Main',
{
	extend : 'Ext.panel.Panel',
	requires : [ 
			'Ext.plugin.Viewport',
			'Ext.tab.Panel',
	        'CapsPay.view.main.MainController',
			'CapsPay.view.main.MainModel',
			'CapsPay.view.header.Header',
			'Ext.ux.TabCloseMenu',
			'CapsPay.view.navigation.NavigationPanel' ],

	xtype : 'app-main',

	controller : 'main',
	plugins : 'viewport',
	
	viewModel : {
		type : 'main'
	},

	layout : {
		type : 'border'
	},
	
	items : [
    {
    	xtype: 'app-header',
    	region: 'north',
    	margin: '0 5 6 5',
    	cls: 'headerPort'
    },
    {
		xtype : 'navigationpanel',
		bind : {
			title : '{name}'
		},
		region : 'west',
		width : 250,
		border: 1,				
		margin: '0 5 2 5',
		//split : true,
		collapsible : true
	},
	{
		region : 'center',
		xtype : 'tabpanel',
		reference : 'centerTabPanel',
		itemId : 'centerTabPanelItemId',
		//frame: true,
		border: 1,
		//bodyPadding: 2,
		margin: '0 5 2 0',
		plugins:{
			ptype:'tabclosemenu'
		}
	}

	]
});


