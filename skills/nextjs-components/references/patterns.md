# Advanced Component Patterns

## 1. Polymorphic Component (as prop)

```typescript
type BoxProps<T extends React.ElementType = "div"> = {
  as?: T
  children: React.ReactNode
  className?: string
} & Omit<React.ComponentPropsWithoutRef<T>, "as" | "className" | "children">

export const Box = <T extends React.ElementType = "div">({
  as,
  children,
  className,
  ...props
}: BoxProps<T>) => {
  const Component = as || "div"
  return (
    <Component className={cn("", className)} {...props}>
      {children}
    </Component>
  )
}

// Usage
<Box as="section" className="p-4">Content</Box>
<Box as="article" className="prose">Article</Box>
```

## 2. Compound Component Pattern

```typescript
type TabsContextType = {
  activeTab: string
  setActiveTab: (tab: string) => void
}

const TabsContext = React.createContext<TabsContextType | null>(null)

const useTabsContext = () => {
  const context = React.useContext(TabsContext)
  if (!context) throw new Error("Must be used within Tabs")
  return context
}

export const Tabs = ({ defaultTab, children }: { defaultTab: string; children: React.ReactNode }) => {
  const [activeTab, setActiveTab] = React.useState(defaultTab)
  return (
    <TabsContext.Provider value={{ activeTab, setActiveTab }}>
      <div className="w-full">{children}</div>
    </TabsContext.Provider>
  )
}

Tabs.List = ({ children }: { children: React.ReactNode }) => (
  <div className="flex border-b">{children}</div>
)

Tabs.Trigger = ({ value, children }: { value: string; children: React.ReactNode }) => {
  const { activeTab, setActiveTab } = useTabsContext()
  return (
    <button
      className={cn(
        "px-4 py-2 text-sm font-medium",
        activeTab === value && "border-b-2 border-primary text-primary"
      )}
      onClick={() => setActiveTab(value)}
    >
      {children}
    </button>
  )
}

Tabs.Content = ({ value, children }: { value: string; children: React.ReactNode }) => {
  const { activeTab } = useTabsContext()
  if (activeTab !== value) return null
  return <div className="p-4">{children}</div>
}
```

## 3. Render Props Pattern

```typescript
type DataListProps<T> = {
  items: T[]
  renderItem: (item: T, index: number) => React.ReactNode
  renderEmpty?: () => React.ReactNode
  className?: string
}

export const DataList = <T,>({
  items,
  renderItem,
  renderEmpty,
  className,
}: DataListProps<T>) => {
  if (items.length === 0) {
    return renderEmpty?.() ?? <p className="text-muted-foreground">No items</p>
  }
  return (
    <ul className={cn("space-y-2", className)}>
      {items.map((item, index) => (
        <li key={index}>{renderItem(item, index)}</li>
      ))}
    </ul>
  )
}
```

## 4. Forwarded Ref Pattern

```typescript
type InputProps = React.ComponentPropsWithoutRef<"input"> & {
  label: string
  error?: string
}

export const Input = React.forwardRef<HTMLInputElement, InputProps>(
  ({ label, error, className, ...props }, ref) => {
    return (
      <div className="space-y-1">
        <label className="text-sm font-medium">{label}</label>
        <input
          ref={ref}
          className={cn(
            "flex h-10 w-full rounded-md border px-3 py-2 text-sm",
            "focus-visible:outline-none focus-visible:ring-2",
            error && "border-destructive",
            className
          )}
          {...props}
        />
        {error && <p className="text-sm text-destructive">{error}</p>}
      </div>
    )
  }
)
Input.displayName = "Input"
```

## 5. Loading Skeleton Pattern

```typescript
type SkeletonProps = {
  className?: string
  variant?: "text" | "circle" | "rect"
  lines?: number
}

export const Skeleton = ({ className, variant = "text", lines = 1 }: SkeletonProps) => {
  if (variant === "circle") {
    return <div className={cn("h-10 w-10 animate-pulse rounded-full bg-muted", className)} />
  }

  return (
    <div className="space-y-2">
      {Array.from({ length: lines }).map((_, i) => (
        <div
          key={i}
          className={cn(
            "h-4 animate-pulse rounded bg-muted",
            i === lines - 1 && lines > 1 && "w-3/4",
            className
          )}
        />
      ))}
    </div>
  )
}
```

## 6. Responsive Container Pattern

```typescript
type ContainerProps = {
  children: React.ReactNode
  className?: string
  size?: "sm" | "md" | "lg" | "xl" | "full"
}

export const Container = ({ children, className, size = "lg" }: ContainerProps) => {
  return (
    <div
      className={cn(
        "mx-auto w-full px-4 sm:px-6 lg:px-8",
        size === "sm" && "max-w-screen-sm",
        size === "md" && "max-w-screen-md",
        size === "lg" && "max-w-screen-lg",
        size === "xl" && "max-w-screen-xl",
        size === "full" && "max-w-full",
        className
      )}
    >
      {children}
    </div>
  )
}
```
