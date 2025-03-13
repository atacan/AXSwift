import Foundation
import AXSwift

/// A class that traverses accessibility elements and extracts text based on specified criteria
public class AccessibilityTraverser {
    /// Represents a text content found in an element
    public struct ElementText {
        public let text: String
        public let attribute: Attribute
        public let element: UIElement
    }
    
    /// Configuration for filtering elements
    public struct FilterConfig {
        public let roles: Set<Role>?
        public let actions: Set<Action>?
        public let textAttributes: Set<Attribute>
        
        public init(roles: Set<Role>? = nil, actions: Set<Action>? = nil, textAttributes: Set<Attribute>) {
            self.roles = roles
            self.actions = actions
            self.textAttributes = textAttributes
        }
    }
    
    /// Traverses the accessibility tree starting from a given element and returns matching elements with their text content
    /// - Parameters:
    ///   - element: The starting UIElement to traverse from
    ///   - config: Configuration for filtering elements and text attributes to extract
    /// - Returns: Array of ElementText containing matching elements and their text content
    public static func traverse(element: UIElement, config: FilterConfig) throws -> [ElementText] {
        var results: [ElementText] = []
        
        // Check if current element matches our criteria
        if let roles = config.roles {
            if let role = try? element.role(), let unwrappedRole = role, roles.contains(unwrappedRole) {
                // Check actions if specified
                if let actions = config.actions {
                    if let elementActions = try? element.actions(), !Set(elementActions).isDisjoint(with: actions) {
                        try extractText(from: element, config: config, results: &results)
                    }
                } else {
                    try extractText(from: element, config: config, results: &results)
                }
            }
        } else {
            // If no roles specified, check actions only
            if let actions = config.actions {
                if let elementActions = try? element.actions(), !Set(elementActions).isDisjoint(with: actions) {
                    try extractText(from: element, config: config, results: &results)
                }
            } else {
                try extractText(from: element, config: config, results: &results)
            }
        }
        
        // Get children and traverse them
        let children: [UIElement]? = try? element.attribute(.children)
        if let children: [UIElement] = children {
            for child in children {
                let childResults = try traverse(element: child, config: config)
                results.append(contentsOf: childResults)
            }
        }
        
        return results
    }
    
    /// Extracts text from an element based on the specified text attributes
    private static func extractText(from element: UIElement, config: FilterConfig, results: inout [ElementText]) throws {
        for attribute in config.textAttributes {
            let value: String? = try! element.attribute(attribute)
            if let value: String = value {
                results.append(ElementText(text: value, attribute: attribute, element: element))
            }
        }
    }
} 
