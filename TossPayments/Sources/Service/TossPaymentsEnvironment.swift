//
//  File.swift
//  
//
//  Created by 김진규 on 2023/03/16.
//

import Foundation

public enum TossPaymentsEnvironment {
    public static var stage: String = defaultStage

    static var scriptStage: String {
        return allowedStages.contains(stage) ? stage : defaultStage
    }

    private static let defaultStage = "v1"
    private static let allowedStages: Set<String> = [defaultStage, "beta", "alpha"]
}
