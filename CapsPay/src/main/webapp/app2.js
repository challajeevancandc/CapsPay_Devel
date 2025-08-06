Ext.application({
    name: "ExcelApp",

    launch: function () {
        Ext.define("ExcelApp.view.excel.ViewerModel", {
            extend: "Ext.app.ViewModel",
            alias: "viewmodel.excelviewer",

            data: {
                //    fileTitle: "Excel Viewer (Read-Only)"
            },

            stores: {
                excelStore: {
                    fields: [],
                    data: []
                }
            }
        });

        Ext.define("ExcelApp.view.excel.ViewerController", {
            extend: "Ext.app.ViewController",
            alias: "controller.excelviewer",

            onAfterRender: function (panel) {
                const me = this;
                const fileUrl = panel.fileUrl;
                if (!fileUrl) {
                    Ext.Msg.alert("Error", "No file URL provided.");
                    return;
                }

                this.getViewModel().set("fileTitle", fileUrl);


                fetch(fileUrl)
                    .then(function (res) {
                        return res.arrayBuffer();
                    })
                    .then(function (arrayBuffer) {
                        const workbook = XLSX.read(arrayBuffer, { type: "array" });
                        const sheetName = workbook.SheetNames[0];
                        const worksheet = workbook.Sheets[sheetName];
                        const range = XLSX.utils.decode_range(worksheet['!ref']);
                        const sheetData = [];

                        // Read sheet row-by-row using .w (formatted text)
                        for (let rowNum = range.s.r; rowNum <= range.e.r; rowNum++) {
                            const row = [];
                            for (let colNum = range.s.c; colNum <= range.e.c; colNum++) {
                                const cellAddress = XLSX.utils.encode_cell({ r: rowNum, c: colNum });
                                const cell = worksheet[cellAddress];
                                row.push(cell?.w ?? null); // only use formatted string
                            }
                            sheetData.push(row);
                        }

                        // Defer to ensure grid is ready
                        Ext.defer(function () {
                            me.loadExcelData(sheetData);
                        }, 100);
                    })
                    .catch(function (err) {
                        Ext.Msg.alert("Error", "Failed to load Excel file: " + err.message);
                    });
            },

            loadExcelData: function (sheetData) {
                const grid = this.lookupReference("excelGrid");

                if (!sheetData || sheetData.length === 0) {
                    Ext.Msg.alert("Error", "Excel file is empty or invalid.");
                    return;
                }

                // Determine max number of columns in all rows
                const maxCols = sheetData.reduce(function (max, row) {
                    return Math.max(max, row.length);
                }, 0);

                // Use first row as column headers
                const columns = [];

                function getExcelColumnName(index) {
                    let name = "";
                    while (index >= 0) {
                        name = String.fromCharCode((index % 26) + 65) + name;
                        index = Math.floor(index / 26) - 1;
                    }
                    return name;
                }

                for (let i = 0; i < maxCols; i++) {
                    columns.push({
                        //   text: headers[i] || ("Column " + (i + 1)),
                        text: getExcelColumnName(i),
                        dataIndex: "col" + i,
                        width: 160
                    });
                }

                // Map all rows (including the first one) to object structure
                const data = sheetData.map(function (row) {
                    const record = {};
                    for (let i = 0; i < maxCols; i++) {
                        record["col" + i] = row[i] !== undefined ? row[i] : null;
                    }
                    return record;
                });

                // Build a new store dynamically
                const store = Ext.create("Ext.data.Store", {
                    fields: columns.map(function (col) {
                        return col.dataIndex;
                    }),
                    data: data
                });

                grid.reconfigure(store, columns);
            }
        });

        Ext.define("ExcelApp.view.excel.Viewer", {
            extend: "Ext.panel.Panel",
            xtype: "excelviewer",

            controller: "excelviewer",
            viewModel: "excelviewer",

            layout: "fit",
            bind: {
                title: "{fileTitle}"
            },

            config: {
                fileUrl: null
            },

            listeners: {
                afterrender: "onAfterRender"
            },

            items: [
                {
                    xtype: "grid",
                    reference: "excelGrid",
                    columns: [] // dynamic
                }
            ]
        });

        // App Entry
        Ext.create("Ext.container.Viewport", {
            layout: "fit",
            items: [
                {
                    xtype: "excelviewer",
                    // fileUrl: "mjbtour.xlsx" // replace with your file
                    //  fileUrl: "BOOTLEGGERS.xlsx"
                   // fileUrl: "CAPS2.xlsx"
                    fileUrl: "pizza.xlsm"
                }
            ]
        });
    }
});
