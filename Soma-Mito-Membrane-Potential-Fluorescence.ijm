dir1 = getDirectory("Choose Source Directory of original images");
resultsDir = dir1+"Binary_images/";
File.makeDirectory(resultsDir);
dir2 = resultsDir;
dir3 = dir1+"Threshold_preview/";
dir4 = dir1+"CSV_results/";
File.makeDirectory(dir3);
File.makeDirectory(dir4);
list2 = getFileList(dir2);

Dialog.create("Mitochondria size cutoff");
Dialog.addNumber("Soma mito minimum area (um2)", 160);
Dialog.addNumber("Neurite mito minimum area (um2)", 0);
Dialog.show();

somaMinArea = Dialog.getNumber();
neuriteMinArea = Dialog.getNumber();
neuriteMaxArea = somaMinArea;
	


Dialog.create("Screen setup");
Dialog.addChoice("Screen setup", newArray("1 screen", "2 screens"), "1 screen");
Dialog.show();

screenSetup = Dialog.getChoice();

if (screenSetup == "1 screen") {
    nucleiX = 5;
    tlX = 450;
    mitoX = 950;
} else {
    nucleiX = 2000;
    tlX = 2600;
    mitoX = 3200;
}

imageY = 100;


processFolder(dir1);


function processFolder(dir1) {
    list = getFileList(dir1);
    list = Array.sort(list);
    for (i = 0; i < list.length; i++) {
        if (endsWith(list[i], ".tif")) {
            processFile(dir1, dir2, list[i]);
        }
    }
} 


function processFile(dir1, dir2, file){
	open(dir1 + File.separator + file);
	print(dir1 + File.separator + file);

	//Split channels and rename		
	title = getTitle();
	run("Split Channels");
	selectWindow("C1-" + title);
	rename("Nuclei");
	selectWindow("C2-" + title);
	rename("Mito");
	selectWindow("C3-" + title);
	rename("TL");
		
	// ---- start from known image ----
	selectWindow("Mito");
	rename("Mito_raw");

    // Get stack info
	selectWindow("Mito_raw");
	getDimensions(w, h, c, s, f);
	isZ = (s > 1);

	// Ask which slices to analyse
	slicesToKeep = "1";

	if (s > 1) {

	    selectWindow("Mito_raw");
	    setSlice(1);
	
	    waitForUser(
	        "Inspect Z-stack",
	        "Image: " + title + "\n\n" +
	        "Use the Z-slider to inspect the stack.\n" +
	        "Write down the slices you want to analyse.\n\n" +
	        "Example: 1,3,7,8\n\n" +
	        "Click OK when you are ready to enter the slice numbers."
	    );
	
	    Dialog.create("Select Z slices for " + title);
	    Dialog.addMessage(
	        "Total slices: " + s + "\n\n" +
	        "Enter slices to analyse as individual images.\n" +
	        "Use commas for non-contiguous slices.\n" +
	        "Example: 1,3,7,8"
	    );
	    Dialog.addString("Slices to analyse", "");
	    Dialog.show();
	
	    slicesToKeep = Dialog.getString();
	
	    if (slicesToKeep == "") {
	        slicesToKeep = "" + getSliceNumber();
	    }
	}

	sliceList = split(slicesToKeep, ",");

	selectWindow("Nuclei");
	//run("Out [-]");
	setLocation(nucleiX, imageY);
	
	selectWindow("TL");
	//run("Out [-]");
	setLocation(tlX, imageY);
	
	
	selectWindow("Mito_raw");
	//run("Out [-]");
	setLocation(mitoX, imageY);


	for (z = 0; z < sliceList.length; z++) {

	    sliceNum = parseInt(sliceList[z]);
	
	    // ===============================
	    // Create single-slice TMRE image
	    // ===============================
		selectWindow("Mito_raw");
		setSlice(sliceNum);
		run("Duplicate...", "title=TMRE_measure duplicate range=" + sliceNum + "-" + sliceNum);
	
	    // ===============================
	    // Create segmentation image from same slice
	    // ===============================
		selectWindow("TMRE_measure");
		run("Duplicate...", "title=Mito_2D duplicate");
	
	    // ===============================
	    // Threshold this slice only
	    // ===============================
	    selectWindow("Mito_2D");
	    //apply3DThreshold(parameters);
		run("Enhance Local Contrast (CLAHE)", "blocksize=50 histogram=256 maximum=10 mask=*None*");
		setOption("BlackBackground", true);
		run("Convert to Mask");
		rename("Mito_2D thresholded");

	
	    // ===============================
	    // SOMA mitochondria: larger objects
	    // ===============================
	    selectWindow("Mito_2D thresholded");
	
	    run("Set Measurements...",
	        "area mean integrated redirect=TMRE_measure decimal=3");
	
	    roiManager("Reset");
	    run("Clear Results");
	
	    run("Analyze Particles...",
	        "size=" + somaMinArea + "-Infinity show=Nothing clear add");
	
		// Show ROIs on TMRE image, not binary image
		selectWindow("TMRE_measure");
		run("Remove Overlay");
		roiManager("Show All");

		    waitForUser(
				    "Check SOMA mito ROIs",
				    "Review/edit large mitochondrial ROIs.\n\n" +
				    "These will be classified as soma mitochondria.\n" +
				    "Delete incorrect ROIs, then click OK.");
				    
				    
		somaCount = roiManager("count");
		
		if (somaCount == 0) {
		    print("No soma mito ROIs kept for " + title + " Z" + sliceNum);
		} else {
		    roiManager("Save", dir3 + "ROI_soma_mito_" + title + "_Z" + sliceNum + ".zip");
		    roiManager("Measure");
		
		    nSoma = nResults();
		
		    for (r = 0; r < nSoma; r++) {
		        setResult("Image", r, title);
		        setResult("Is_Zstack", r, isZ);
		        setResult("Z_slice", r, sliceNum);
		        setResult("Measurement", r, "Soma_mitochondria");
		    }
		
		    updateResults();
		    saveAs("Results", dir4 + "TMRE_soma_mito_results_" + title + "_Z" + sliceNum + ".csv");
		}

	
		    // Save binary mask for this slice
		    selectWindow("Mito_2D thresholded");
		    saveAs("TIFF", dir2 + "Binary_" + title + "_Z" + sliceNum + ".tif");
	
			// ===============================
			// Manual QC decision
			// ===============================
			selectWindow("TMRE_measure");
			Dialog.create("Segmentation QC");
			Dialog.addString("Keep this slice? Type y or n", "y");
			Dialog.show();
			
			qcKeep = Dialog.getString();
			//selectWindow("Mito_2D thresholded");
			// Save QC decision
			run("Clear Results");
			setResult("Image", 0, title);
			setResult("Z_slice", 0, sliceNum);
			setResult("Keep", 0, qcKeep);
			setResult("QC_type", 0, "Segmentation");
			updateResults();
			
			saveAs("Results", dir4 + "QC_segmentation_SvN_" + title + "_Z" + sliceNum + ".csv");
			
		    // ===============================
		    // Background fluorescence for this slice
		    // ===============================
		    /*
		    selectWindow("TMRE_measure");
		
		    roiManager("Reset");
		    run("Clear Results");
		
		    run("Set Measurements...",
		        "area mean integrated min max decimal=3");
		
		    waitForUser(
		        "Draw 3 background ROIs",
		        "Image: " + title + "\n" +
		        "Z slice: " + sliceNum + "\n\n" +
		        "Draw 3 background ROIs on this slice.\n" +
		        "Add each ROI to ROI Manager by pressing t.\n\n" +
		        "Click OK when 3 ROIs are in ROI Manager."
		    );
	
			nROIs = roiManager("count");
			
			if (nROIs < 1) {
			    showMessage("Warning", "No background ROIs were added for:\n" + title + ", Z slice " + sliceNum + "\n\nSkipping background measurement for this slice.");
			} else {
		
		    roiManager("Measure");
		
		    nBg = nResults();
		
		    for (r = 0; r < nBg; r++) {
		        setResult("Image", r, title);
		        setResult("Is_Zstack", r, isZ);
		        setResult("Z_slice", r, sliceNum);
		        setResult("Measurement", r, "Background");
		        setResult("ROI_Label", r, "Background_" + (r + 1));
		    }
		
		    updateResults();
		
		    saveAs("Results", dir4 + "Background_results_" + title + "_Z" + sliceNum + ".csv");
			}
		*/
			//if (isOpen("Mito_2D thresholded")) close("Mito_2D thresholded");
			if (isOpen("TMRE_measure")) close("TMRE_measure");
			if (isOpen("Exception"))  close("Exception");

	}

	close("*");
}

//close("*");
exit("Done");
