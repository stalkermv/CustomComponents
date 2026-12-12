# Getting started

Add the package, then import it.

## Installation

```swift
.package(url: "https://github.com/stalkermv/CustomComponents.git", from: "2.0.0-beta.5")
```

## Run an async action

`AsyncButton` disables itself while the action runs and sets the `isLoading`
environment value for its label.

```swift
import CustomComponents

AsyncButton {
    await model.save()
} label: {
    Text("Save")
}
```

## Choose from a set

The type of the binding decides the selection mode: a value, an optional value
or a `Set`.

```swift
CustomPicker(selection: $tags) {
    ForEach(Tag.allCases) { tag in
        Text(tag.title).tag(tag)
    }
}
```

## Parse typed input

```swift
CustomTextField("Amount", value: $amount, format: .currency(code: "USD"))
    .parseBehavior(.lenient.debounced(.milliseconds(300)))
```

A parse failure is published in the `customTextFieldParseError` environment value
for the style to show.
