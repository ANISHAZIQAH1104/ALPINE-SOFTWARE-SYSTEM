package model;

public class ServiceRequest {
    private int requestID;
    private String requestTitle;
    private String requestRemark;
    private String assignedTo;
    private String assignStatus;
    private String assignedDate;
    private int assignLevel;
    private String requestEvidence;
    private String completionEvidence;
    private String completeDate;
    private String requestType;
    private int companyPackageID;
    private int userID;
    private int categoryID;

    // Medan tambahan hasil JOIN untuk paparan JSP
    private String compName;
    private String categoryName;

    public ServiceRequest() {}

    public int getRequestID() { return requestID; }
    public void setRequestID(int requestID) { this.requestID = requestID; }

    public String getRequestTitle() { return requestTitle; }
    public void setRequestTitle(String requestTitle) { this.requestTitle = requestTitle; }

    public String getRequestRemark() { return requestRemark; }
    public void setRequestRemark(String requestRemark) { this.requestRemark = requestRemark; }

    public String getAssignedTo() { return assignedTo; }
    public void setAssignedTo(String assignedTo) { this.assignedTo = assignedTo; }

    public String getAssignStatus() { return assignStatus; }
    public void setAssignStatus(String assignStatus) { this.assignStatus = assignStatus; }

    public String getAssignedDate() { return assignedDate; }
    public void setAssignedDate(String assignedDate) { this.assignedDate = assignedDate; }

    public int getAssignLevel() { return assignLevel; }
    public void setAssignLevel(int assignLevel) { this.assignLevel = assignLevel; }

    public String getRequestEvidence() { return requestEvidence; }
    public void setRequestEvidence(String requestEvidence) { this.requestEvidence = requestEvidence; }

    public String getCompletionEvidence() { return completionEvidence; }
    public void setCompletionEvidence(String completionEvidence) { this.completionEvidence = completionEvidence; }

    public String getCompleteDate() { return completeDate; }
    public void setCompleteDate(String completeDate) { this.completeDate = completeDate; }

    public String getRequestType() { return requestType; }
    public void setRequestType(String requestType) { this.requestType = requestType; }

    public int getCompanyPackageID() { return companyPackageID; }
    public void setCompanyPackageID(int companyPackageID) { this.companyPackageID = companyPackageID; }

    public int getUserID() { return userID; }
    public void setUserID(int userID) { this.userID = userID; }

    public int getCategoryID() { return categoryID; }
    public void setCategoryID(int categoryID) { this.categoryID = categoryID; }

    public String getCompName() { return compName; }
    public void setCompName(String compName) { this.compName = compName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
}