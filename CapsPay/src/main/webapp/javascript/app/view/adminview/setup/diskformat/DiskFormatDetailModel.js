/**
 * Admin's setup - disk format detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.diskformat.DiskFormatDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DiskFormat' ],
	alias : 'viewmodel.setup-diskformatdetail-viewmodel',
	stores : {
		/* DiskFormat store declaration */
		setupDiskFormatList : {
			model : 'CapsPay.model.setup.DiskFormat',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'diskFormatController/getDiskFormatList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});